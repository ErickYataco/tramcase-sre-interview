# Infra behavior
s3_versioning_enabled = true # critical for recovery
enable_kms_encryption = true
kms_key_arn           = "arn:aws:kms:us-east-1:559749677311:key/PRODUCTION_KMS_KEY"

# Queue tuning
sqs_visibility_timeout        = 300    # longer processing
sqs_message_retention_seconds = 604800 # 7 days (max debugging window)
sqs_max_receive_count         = 5      # tolerate retries before DLQ

# Logs
log_retention_days = 90 # audit + incident analysis