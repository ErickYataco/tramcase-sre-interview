# TramCase SRE/Platform Engineer assignment submission

This repository implements the requested `document-processor` platform setup using Terraform, Helm, and ArgoCD. It covers AWS infrastructure, Kubernetes deployment patterns, monitoring, alerting, and a GitOps promotion flow. The implementation follows the assignment requirements for IRSA, S3, SQS, CloudWatch Logs, autoscaling, Prometheus Operator resources, and environment-specific configuration.

## What is included

- Terraform module at `terraform/modules/service-base`
- Terragrunt parent configuration with generated backend and provider configuration
- Environment examples under `terraform/environments/staging/document-processor` and `terraform/environments/production/document-processor`
- Helm chart under `charts/document-processor`
- ArgoCD Applications for staging and production under `argocd/`

## Repository structure

```text
your-submission/
├── README.md
├── terraform/
│   ├── root.hcl
│   ├── variables_global.hcl
│   ├── modules/
│   │   └── service-base/
│   └── region/
│       ├── terragrunt.hcl
├── charts/
│   └── document-processor/
├── docs/
└── .github/workflows/
```

## Prerequisites

- Terraform >= 1.6
- Terragrunt >= 0.55
- AWS provider ~> 6.2
- Helm >= 3.12
- kubectl >= 1.28
- Access to an EKS cluster with OIDC enabled
- Prometheus Operator installed for `ServiceMonitor` and `PrometheusRule`
- ArgoCD installed in the target cluster

## Part 1: Terraform module

The module provisions:

- IAM role for Kubernetes service account (IRSA)
- Trust policy for the EKS OIDC provider`
- Least-privilege access to S3, SQS, and CloudWatch Logs
- S3 bucket with versioning, encryption, lifecycle policy, and public access block
- SQS queue plus dead-letter queue
- CloudWatch Log Group with configurable retention

### Design choices

- **Least privilege**: S3 access is limited to the configured `document_prefix` rather than the full bucket.
- **Encryption by default**: AWS-managed encryption is enabled by default; customer-managed KMS can be turned on with inputs.
- **Terragrunt parent config**: backend and provider configuration are generated centrally from `root.hcl`, reducing per-environment duplication.
- **Account safety**: the AWS provider uses `allowed_account_ids` so the environment cannot accidentally apply into the wrong account.

### Terragrunt backend and provider pattern

The Terragrunt layout is based on a parent `root.hcl` and `variables_global.hcl`:

- `root.hcl` generates the S3 backend and AWS provider
- `variables_global.hcl` exposes the non-production and production AWS account IDs
- environment-level `terragrunt.hcl` files only define service-specific inputs

## Part 2: Kubernetes manifests with Helm

I used Helm for the multi-environment requirement because it keeps shared manifests DRY while letting staging and production override replicas, resource limits, log levels, and IRSA role annotations cleanly.

### Included Kubernetes resources

- Deployment
- ServiceAccount with IRSA annotation
- ConfigMap
- Service
- HorizontalPodAutoscaler
- PodDisruptionBudget
- ServiceMonitor
- PrometheusRule

### Security choices

- Pod runs as non-root
- Read-only root filesystem
- All Linux capabilities dropped
- Secrets are referenced from an existing Kubernetes Secret
- Service account token is used only for IRSA integration

## Part 3: GitOps and ArgoCD


## Promotion Flow

This repository uses a **GitOps + Terragrunt environment-branch model**:

- `staging` branch → staging cluster / staging AWS account
- `production` branch → production cluster / production AWS account

Each environment keeps its **own configuration** and is deployed independently.
Promotion does **not** mean merging full environment branches, because that would risk overwriting environment-specific values such as replica counts, resource limits, feature flags, queue names, or other settings.

Instead:

> **Promotion moves approved versions and environment-specific infrastructure changes, not environment configuration wholesale.**

### Kubernetes / Argo CD Promotion

1. A new version of the application image and/or Helm chart is built and published.
2. A pull request is opened against the `staging` branch to update the staging deployment references, such as:
   - image tag
   - chart version
   - environment-specific Kubernetes values if required for staging only
3. The **staging Argo CD Application**, which watches the `staging` branch, syncs those changes to the **staging cluster**.
4. Validate:
   - deployment health
   - queue processing
   - logs and metrics
   - alert behavior
   - functional/business checks
5. To promote to production, open a **separate pull request against the `production` branch**.
6. Update only the approved production release references, such as:
   - image tag
   - chart version
7. Keep all **production-specific values unchanged**.
8. The **production Argo CD Application**, which watches the `production` branch, syncs the approved version to the **production cluster**.

### Terraform / Terragrunt Promotion

Infrastructure is promoted separately from Argo CD.

Terraform is managed through **Terragrunt**, and the environment is selected through the `TG_ENV` variable.
The parent Terragrunt configuration resolves the correct AWS account and EKS cluster settings for each environment.

1. A new version of the Terraform module and/or infrastructure changes is prepared and versioned, for example a new module release such as `v1.2.0`.

2. A pull request is opened against the `staging` branch to update the infrastructure references, such as:
   - Terraform module version, for example `ref=v1.2.0`
   - environment-specific inputs if required for staging only

3. After merge, infrastructure changes are applied to the staging environment:

```bash
export TG_ENV=staging
terragrunt run-all plan
terragrunt run-all apply
```

4. The Terragrunt configuration ensures:
   - deployment to the correct staging AWS account
   - correct EKS cluster configuration
   - isolated backend state per environment

5. Validate infrastructure behavior in staging:
   - S3 access and lifecycle policies
   - SQS queue processing and DLQ behavior
   - IAM roles and IRSA permissions
   - logging and monitoring integration

6. To promote to production, open a separate pull request against the `production` branch.

7. Update only the approved infrastructure references, such as:
   - Terraform module version, for example `ref=v1.2.0`
   - required production-specific adjustments if needed

8. Keep all production-specific configuration unchanged, including:
   - scaling parameters
   - resource sizing
   - environment-specific inputs

9. After approval, apply infrastructure changes to production:

```bash
export TG_ENV=production
terragrunt run-all plan
terragrunt run-all apply
```

10. The Terragrunt configuration ensures:
    - deployment to the correct production AWS account
    - correct cluster and networking configuration
    - isolated production state


This gives a very clear promotion story for reviewers: production is not simply another values file in the same live branch; it is a separate, promotable Git state.

### Rollback flow

There are two valid rollback paths in ArgoCD:

- **Preferred GitOps rollback**: revert the bad commit in Git and let ArgoCD reconcile back to the last known-good desired state.
- **Fast operational rollback**: from the ArgoCD UI, sync or roll back to a previous successful application revision.

I would document both, but I would still treat the Git revert as the primary method because it keeps Git as the single source of truth and avoids drift.

For terraform

- Revert the Terraform changes in the target environment branch
- Re-apply using Terragrunt:

```bash
export TG_ENV=production
terragrunt run-all apply
```

This restores the previous infrastructure state while keeping Git as the source of truth.


### Note on This Implementation

Due to time constraints in this assignment:

Helm chart and Terraform module code are included in this repository

However, the structure is designed so they can easily be:

   - extracted into separate repositories
   - versioned independently
   - consumed via version references

## Cost optimization considerations

The repository includes a few cost-conscious defaults:

- S3 lifecycle policy moves older objects to **Standard-IA** after 90 days and deletes them after 365 days.
- CloudWatch log retention is capped at 30 days.
- HPA avoids keeping peak replica counts running permanently.
- Staging and production use different sizing through values files.
- Production-only KMS is enabled in the sample Terragrunt config to avoid paying CMK overhead where it is not required in non-production.

If I had more time, I would strengthen cost optimization further by adding:

- KEDA-based autoscaling on SQS depth
- S3 Intelligent-Tiering as an optional module input
- dashboards for log volume, queue backlog, and pod churn
- environment-specific HPA maximums based on actual throughput

## Monitoring and alerts

The chart includes:

- `ServiceMonitor` scraping `/metrics` every 30 seconds
- High error rate alert for 5xx responses over 5 minutes
- Queue depth alert for sustained backlog over 10 minutes
- Pod restart alert for restart spikes over 15 minutes

## What I would improve with more time

- Add KEDA for queue-based autoscaling using SQS depth
- Add topology spread constraints and anti-affinity
- Add Helm unit tests and policy checks with Checkov/Conftest
- Add promotion automation between `main` and `production`
- Add optional customer-managed KMS key creation inside the module

