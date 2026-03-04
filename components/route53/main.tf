# components/route53/main.tf
# Reads VPC outputs from remote state so vpc_id never needs to be manually hardcoded.
# For private zones, the VPC association is injected automatically.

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

  # For private zones, auto-inject VPC association from remote state.
  # Public zones pass through unchanged.
  zones = {
    for name, zone in var.zones : name => merge(zone, {
      vpc = zone.private_zone ? { main = { vpc_id = local.vpc_id } } : null
    })
  }
}

module "dns" {
  source = "../../modules/route53"

  zones = local.zones
  tags  = var.tags
}
