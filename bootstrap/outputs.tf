output "s3_bucket_name" {
  description = "The name of the S3 bucket for Terraform state"
  value       = aws_s3_bucket.terraform_state.bucket
}

output "kms_key_arn" {
  description = "The ARN of the KMS key (null if enable_kms_encryption = false)"
  value       = var.enable_kms_encryption ? aws_kms_key.terraform_state[0].arn : null
}

output "dynamodb_table_name" {
  description = "The name of the DynamoDB table used for state locking"
  value       = aws_dynamodb_table.terraform_locks.name
}
