module "sg" {
  source = "../../modules/security_group"

  name        = "example-sg"
  description = "Basic Security Group Example"
  vpc_id      = "vpc-12345" # Replace with actual VPC ID to test

  ingress_rules = [
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["10.0.0.0/8"]
    }
  ]
}
