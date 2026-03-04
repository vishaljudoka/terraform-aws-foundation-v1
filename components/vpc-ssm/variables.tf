variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "state_bucket" {
  description = "S3 bucket for Terraform state"
  type        = string
  default     = ""
}

variable "allowed_cidrs" {
  description = "List of CIDR blocks"
  type        = list(string)
  default     = []
}

variable "create_s3_gateway_endpoint" {
  description = "Create S3 gateway"
  type        = bool
  default     = false
}

variable "route_table_ids" {
  description = "Route table IDs for S3 gateway"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
