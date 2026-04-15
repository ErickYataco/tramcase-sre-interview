output "iam_role_arn" {
  description = "IAM role ARN for the Kubernetes service account."
  value       = aws_iam_role.service.arn
}

output "s3_bucket_name" {
  description = "S3 bucket name used for document storage."
  value       = aws_s3_bucket.documents.bucket
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN used for document storage."
  value       = aws_s3_bucket.documents.arn
}

output "sqs_queue_url" {
  description = "Primary SQS queue URL."
  value       = aws_sqs_queue.jobs.url
}

output "sqs_queue_arn" {
  description = "Primary SQS queue ARN."
  value       = aws_sqs_queue.jobs.arn
}

output "sqs_dlq_url" {
  description = "Dead-letter queue URL."
  value       = aws_sqs_queue.jobs_dlq.url
}

output "log_group_name" {
  description = "CloudWatch Log Group name."
  value       = aws_cloudwatch_log_group.service.name
}
