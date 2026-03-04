module "security_group" {
  source  = "terraform-aws-modules/security-group/aws"
  version = "5.2.0"

  name        = var.name
  description = var.description
  vpc_id      = var.vpc_id

  ingress_with_cidr_blocks = [
    for rule in var.ingress_rules : {
      from_port   = rule.from_port
      to_port     = rule.to_port
      protocol    = rule.protocol
      description = "Managed by Terraform"
      cidr_blocks = join(",", rule.cidr_blocks)
    }
  ]

  egress_with_cidr_blocks = [
    for rule in var.egress_rules : {
      from_port   = rule.from_port
      to_port     = rule.to_port
      protocol    = rule.protocol
      description = "Managed by Terraform"
      cidr_blocks = join(",", rule.cidr_blocks)
    }
  ]

  tags = var.tags
}
