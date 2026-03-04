variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "state_bucket" {
  description = "S3 bucket name used for remote state lookups"
  type        = string
}

variable "vpc_id" {
  description = "(Unused - resolved via remote state) Kept for tfvars compatibility"
  type        = string
  default     = ""
}

variable "security_groups" {
  description = "Map of security groups to create"
  type = map(object({
    description   = string
    ingress_rules = list(object({
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = list(string)
    }))
  }))
  default = {}
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
