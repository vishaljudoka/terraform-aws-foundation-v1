# modules/route53/main.tf
# Creates one Route53 hosted zone per entry in var.zones using for_each.
# Supports both public and private zones with per-zone records.

module "dns" {
  source   = "terraform-aws-modules/route53/aws"
  version  = "6.4.0"
  for_each = var.zones

  name         = each.key
  comment      = each.value.comment
  private_zone = each.value.private_zone
  vpc          = each.value.vpc
  records      = each.value.records

  tags = var.tags
}
