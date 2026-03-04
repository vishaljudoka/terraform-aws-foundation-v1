# components/vpc/main.tf
# Wrapper module that configures backend/provider and calls the reusable VPC module.

module "vpc" {
  source = "../../modules/vpc"

  environment = var.environment
  vpc_cidr    = var.vpc_cidr
  azs         = var.azs

  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets

  single_nat_gateway = var.single_nat_gateway
  enable_nat_gateway = var.enable_nat_gateway

  tags = var.tags
}
