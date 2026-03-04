# components/vpc-ssm/main.tf

# --- Remote State: Read VPC outputs automatically ---
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = var.state_bucket
    key    = "${var.environment}/${var.aws_region}/vpc/terraform.tfstate"
    region = var.aws_region
  }
}

locals {
  vpc_id     = data.terraform_remote_state.vpc.outputs.vpc_id
  subnet_ids = data.terraform_remote_state.vpc.outputs.private_subnet_ids
}

module "vpc_endpoints" {
  source = "../../modules/vpc-ssm"

  name_prefix                = var.environment
  vpc_id                     = local.vpc_id
  subnet_ids                 = local.subnet_ids
  allowed_cidrs              = var.allowed_cidrs
  create_s3_gateway_endpoint = var.create_s3_gateway_endpoint
  route_table_ids            = var.route_table_ids
  
  tags = var.tags
}
