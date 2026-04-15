
locals {
  name_prefix = "${var.service_name}-${var.environment}"

  common_tags = merge(var.tags, {
    Service     = var.service_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Component   = "document-processing"
  })

  oidc_provider_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.eks_oidc_issuer}"
  kms_key_arn       = var.enable_kms_encryption ? var.kms_key_arn : null
}

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}
