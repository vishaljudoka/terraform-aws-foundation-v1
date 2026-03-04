# components/security_groups/main.tf
# Reads VPC outputs from remote state so vpc_id never needs to be manually hardcoded.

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
  vpc_id = data.terraform_remote_state.vpc.outputs.vpc_id
}

module "sgs" {
  source   = "../../modules/security_group"
  for_each = var.security_groups

  name          = "${each.key}-sg-${var.environment}"
  description   = each.value.description
  vpc_id        = local.vpc_id
  ingress_rules = each.value.ingress_rules

  tags = var.tags
}
