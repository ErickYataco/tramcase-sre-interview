resource "aws_sqs_queue" "jobs_dlq" {
  name                       = "${local.name_prefix}-jobs-dlq"
  message_retention_seconds  = 1209600
  kms_master_key_id          = var.enable_kms_encryption ? var.kms_key_arn : null
  sqs_managed_sse_enabled    = var.enable_kms_encryption ? null : true
  visibility_timeout_seconds = var.sqs_visibility_timeout
  tags                       = local.common_tags
}

resource "aws_sqs_queue" "jobs" {
  name                       = "${local.name_prefix}-jobs"
  message_retention_seconds  = var.sqs_message_retention_seconds
  visibility_timeout_seconds = var.sqs_visibility_timeout
  kms_master_key_id          = var.enable_kms_encryption ? var.kms_key_arn : null
  sqs_managed_sse_enabled    = var.enable_kms_encryption ? null : true

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.jobs_dlq.arn
    maxReceiveCount     = var.sqs_max_receive_count
  })

  tags = local.common_tags
}

resource "aws_cloudwatch_log_group" "service" {
  name              = "/aws/${var.service_name}/${var.environment}"
  retention_in_days = var.log_retention_days
  kms_key_id        = var.enable_kms_encryption ? var.kms_key_arn : null
  tags              = local.common_tags
}
