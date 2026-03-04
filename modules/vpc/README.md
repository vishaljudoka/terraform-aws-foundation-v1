# VPC Module

A pure Terraform module to provision a VPC, including public/private subnets, Internet Gateway, and highly available or single NAT Gateways.

## Notice: No Provider or Backend Code
This module contains _only_ resources. It relies on the calling component (root module) to define `provider "aws"` and `backend` blocks.

## Usage
Calling this module from a component wrapper:

```hcl
module "vpc" {
  source = "../../modules/vpc"

  environment = var.environment
  vpc_cidr    = var.vpc_cidr
  azs         = var.azs

  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets

  single_nat_gateway = true
  enable_nat_gateway = true

  tags = var.tags
}
```
