# Security Group Module

A pure reusable Terraform module for creating Security Groups and defining ingress/egress rules dynamically.

## Usage

```hcl
module "web_sg" {
  source = "../../modules/security_group"

  name        = "web-server-sg"
  description = "Security group for web servers"
  vpc_id      = "vpc-12345"

  ingress_rules = [
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]

  # egress is default allow all if not provided
}
```
