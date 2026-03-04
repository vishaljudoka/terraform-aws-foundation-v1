provider "aws" {
  region = var.aws_region

  default_tags {
    tags = merge(
      {
        Project   = "terraform-aws-foundation-v1"
        ManagedBy = "Terraform"
      },
      var.tags
    )
  }
}
