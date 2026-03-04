locals {
  bucket_name = var.state_bucket_name
}

# KMS Key for S3 Bucket encryption (optional - only created if enable_kms_encryption = true)
resource "aws_kms_key" "terraform_state" {
  count                   = var.enable_kms_encryption ? 1 : 0
  description             = "This key is used to encrypt bucket objects"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}

resource "aws_kms_alias" "key_alias" {
  count         = var.enable_kms_encryption ? 1 : 0
  name          = "alias/${local.bucket_name}-key"
  target_key_id = aws_kms_key.terraform_state[0].key_id
}

# S3 Bucket for Terraform State
resource "aws_s3_bucket" "terraform_state" {
  bucket = local.bucket_name

  # Prevent accidental deletion of this S3 bucket
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      # If KMS is enabled, use aws:kms with the generated key; otherwise use free AES-256
      kms_master_key_id = var.enable_kms_encryption ? aws_kms_key.terraform_state[0].arn : null
      sse_algorithm     = var.enable_kms_encryption ? "aws:kms" : "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket                  = aws_s3_bucket.terraform_state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# DynamoDB Table for Terraform State Locking
# Uses PROVISIONED mode with minimum capacity to stay within the AWS free tier
resource "aws_dynamodb_table" "terraform_locks" {
  name           = "terraform-locks"
  billing_mode   = "PROVISIONED"
  read_capacity  = 1
  write_capacity = 1
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name    = "terraform-locks"
    Purpose = "Terraform State Locking"
  }
}
