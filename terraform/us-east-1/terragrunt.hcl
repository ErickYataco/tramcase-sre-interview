include "root" {
  path   = find_in_parent_folders("root.hcl")
  expose = true
}

terraform {
  source = "../modules/service-base"
}

locals {
  aws_account_id = include.root.locals.aws_account_id
  aws_region     = include.root.locals.aws_region
  environment    = include.root.locals.environment
  eks_config     = include.root.locals.eks_config
}

inputs = {
  service_name                    = "document-processor"
  environment                     = local.environment
  eks_cluster_arn                 = local.eks_config.eks_cluster_arn
  eks_oidc_issuer                 = local.eks_config.eks_oidc_issuer
  kubernetes_namespace            = "document-processor"
  kubernetes_service_account_name = "document-processor"
  document_prefix                 = "documents/"
  s3_versioning_enabled           = true
  sqs_visibility_timeout          = 300
  log_retention_days              = 30
  enable_kms_encryption           = true

  tags = {
    Team        = "platform"
    Environment = local.environment
    ManagedBy   = "terragrunt"
    AccountId   = local.aws_account_id
  }
}