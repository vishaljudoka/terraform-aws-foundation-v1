# components/ec2/main.tf
# Reads VPC and Security Group outputs from remote state automatically.

# --- Remote State: Read VPC outputs ---
data "terraform_remote_state" "vpc" {
  backend = "s3"
  config = {
    bucket = var.state_bucket
    key    = "${var.environment}/${var.aws_region}/vpc/terraform.tfstate"
    region = var.aws_region
  }
}

# --- Remote State: Read Security Group outputs ---
data "terraform_remote_state" "security_groups" {
  backend = "s3"
  config = {
    bucket = var.state_bucket
    key    = "${var.environment}/${var.aws_region}/security_groups/terraform.tfstate"
    region = var.aws_region
  }
}

locals {
  # Merge public and private subnet maps into one lookup table:
  # { "public-a" = "subnet-xxx", "private-a" = "subnet-yyy", ... }
  subnet_map = merge(
    data.terraform_remote_state.vpc.outputs.public_subnet_map,
    data.terraform_remote_state.vpc.outputs.private_subnet_map
  )
  sg_ids = values(data.terraform_remote_state.security_groups.outputs.security_group_ids)
}

module "instances" {
  source   = "../../modules/ec2"
  for_each = var.instances

  name          = "${each.key}-${var.environment}"
  instance_type = each.value.instance_type
  ami           = each.value.ami
  environment   = var.environment

  # Subnet resolution priority:
  # 1. explicit subnet_id  → use as-is
  # 2. subnet_key          → look up in merged subnet map (e.g. "private-a", "public-b")
  # 3. fallback            → distribute across private subnets by instance index
  subnet_id = (
    each.value.subnet_id != null
    ? each.value.subnet_id
    : each.value.subnet_key != null
    ? local.subnet_map[each.value.subnet_key]
    : local.subnet_map["private-${element(["1a", "1b", "1c", "1d"], index(keys(var.instances), each.key))}"]
  )

  vpc_security_group_ids = (
    each.value.vpc_security_group_ids != null && length(each.value.vpc_security_group_ids) > 0
    ? each.value.vpc_security_group_ids
    : local.sg_ids
  )

  tags = var.tags
}

