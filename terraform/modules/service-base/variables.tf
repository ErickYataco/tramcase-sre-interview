variable "service_name" {
  description = "Service name used for resource naming."
  type        = string
}

variable "environment" {
  description = "Deployment environment, for example staging or production."
  type        = string
}

variable "eks_cluster_arn" {
  description = "EKS cluster ARN. Included for context and tagging."
  type        = string
}

variable "eks_oidc_issuer" {
  description = "EKS OIDC issuer without the https:// prefix."
  type        = string
}

variable "kubernetes_namespace" {
  description = "Kubernetes namespace allowed to assume the IRSA role."
  type        = string
  default     = "document-processor"
}

variable "kubernetes_service_account_name" {
  description = "Kubernetes service account name allowed to assume the IRSA role."
  type        = string
  default     = "document-processor"
}

variable "document_prefix" {
  description = "Allowed S3 object prefix for the service."
  type        = string
  default     = "documents/"
}

variable "s3_versioning_enabled" {
  description = "Enable S3 bucket versioning."
  type        = bool
  default     = true
}

variable "enable_kms_encryption" {
  description = "Enable customer-managed KMS encryption for SQS."
  type        = bool
  default     = false
}

variable "kms_key_arn" {
  description = "KMS key ARN to use when enable_kms_encryption is true."
  type        = string
  default     = null

  validation {
    condition     = var.enable_kms_encryption == false || var.kms_key_arn != null
    error_message = "kms_key_arn must be provided when enable_kms_encryption is true."
  }
}

variable "sqs_visibility_timeout" {
  description = "SQS visibility timeout in seconds."
  type        = number
  default     = 300
}

variable "sqs_message_retention_seconds" {
  description = "Message retention for the primary queue in seconds."
  type        = number
  default     = 604800
}

variable "sqs_max_receive_count" {
  description = "How many receives before messages move to the DLQ."
  type        = number
  default     = 3
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Common tags applied to all resources."
  type        = map(string)
  default     = {}
}
