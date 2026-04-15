# Infra behavior
s3_versioning_enabled = false   # cheaper, not critical
enable_kms_encryption = false   # optional in non-prod

# Queue tuning
sqs_visibility_timeout        = 120   # faster retry cycles
sqs_message_retention_seconds = 86400 # 1 day (debug only)
sqs_max_receive_count         = 2     # fail fast

# Logs
log_retention_days = 7   # short retention to reduce cost