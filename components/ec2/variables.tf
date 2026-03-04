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

variable "instances" {
  description = "Map of instances to create"
  type = map(object({
    instance_type          = string
    ami                    = optional(string)
    subnet_key             = optional(string)       # Logical name e.g. "private-a" or "public-b"
    subnet_id              = optional(string)       # Raw ID override (takes precedence over subnet_key)
    vpc_security_group_ids = optional(list(string)) # If empty, all SGs from security_groups state are used
  }))
}

variable "tags" {
  description = "Additional tags for resources"
  type        = map(string)
  default     = {}
}
