# modules/route53/variables.tf

variable "zones" {
  description = "Map of Route53 hosted zones to create, keyed by domain name"
  type = map(object({
    comment      = optional(string, "Managed by Terraform")
    private_zone = optional(bool, false)
    vpc = optional(map(object({
      vpc_id     = string
      vpc_region = optional(string)
    })), null)
    records = optional(map(object({
      type    = string
      ttl     = optional(number, 300)
      records = optional(list(string))
    })), {})
  }))
}

variable "tags" {
  description = "Additional tags for Route53 zones"
  type        = map(string)
  default     = {}
}
