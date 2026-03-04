variable "aws_region" {
  description = "AWS region to deploy the bootstrap resources"
  type        = string
}

variable "state_bucket_name" {
  description = "Name of the S3 bucket to store Terraform state"
  type        = string
}

variable "tags" {
  description = "Default tags applied to all resources"
  type        = map(string)
  default = {
    Environment = "Management"
    Purpose     = "Terraform Bootstrap"
  }
}

variable "enable_kms_encryption" {
  description = "Whether to create a KMS key for S3 bucket encryption. If false, AES-256 (SSE-S3) is used at no cost."
  type        = bool
  default     = false
}
