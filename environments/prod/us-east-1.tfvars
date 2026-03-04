aws_region  = "us-east-1"
environment = "prod"
vpc_cidr    = "10.1.0.0/16"

azs             = ["us-east-1a", "us-east-1b"]
public_subnets  = ["10.1.1.0/24", "10.1.2.0/24"]
private_subnets = ["10.1.11.0/24", "10.1.12.0/24"]

enable_nat_gateway = true
single_nat_gateway = false

tags = {
  Project     = "terraform-aws-foundation-v2"
  Environment = "prod"
}

# -------------------------------------------------------------
# Placeholder values for dependent components 
# (Update these with outputs from VPC & Security Group runs)
# -------------------------------------------------------------
vpc_id          = "vpc-00000000000000000"
subnet_ids      = ["subnet-11111111111111111", "subnet-22222222222222222"] # Required by vpc-ssm & ec2
route_table_ids = ["rtb-33333333333333333"] # Required by vpc-ssm S3 Gateway

# --- Security Groups (components/security_groups) ---
security_groups = {
  bastion = {
    description = "Admin access"
    ingress_rules = [
      { from_port = 22, to_port = 22, protocol = "tcp", cidr_blocks = ["10.1.0.0/8"] }
    ]
  }
  app = {
    description = "App tier"
    ingress_rules = [
      { from_port = 8443, to_port = 8443, protocol = "tcp", cidr_blocks = ["10.1.0.0/16"] },
      { from_port = 22, to_port = 22, protocol = "tcp", cidr_blocks = ["10.1.0.0/16"] }
    ]
  }
  db = {
    description = "Database"
    ingress_rules = [
      { from_port = 5432, to_port = 5432, protocol = "tcp", cidr_blocks = ["10.1.11.0/24", "10.1.12.0/24"] }
    ]
  }
}

# --- EC2 Instances (components/ec2) ---
instances = {
  linux-01 = {
    instance_type          = "t3.medium"
    ami                    = "ami-0c55b159cbfafe1f0" # Placeholder Amazon Linux 2 AMI
    subnet_id              = "subnet-11111111111111111"
    vpc_security_group_ids = ["sg-00000000000000001", "sg-00000000000000002"] # bastion, app
  }
  linux-02 = {
    instance_type          = "t3.medium"
    ami                    = "ami-0c55b159cbfafe1f0"
    subnet_id              = "subnet-22222222222222222"
    vpc_security_group_ids = ["sg-00000000000000001", "sg-00000000000000002"]
  }
}

# --- Route53 (components/route53) ---
zone_name = "foundation.local"
records = [
  {
    name    = "mgmt"
    type    = "A"
    ttl     = 300
    records = ["10.1.11.50"]
  },
  {
    name    = "prod"
    type    = "A"
    ttl     = 300
    records = ["10.1.12.50"]
  }
]

# --- VPC-SSM Interface Endpoints (components/vpc-ssm) ---
allowed_cidrs              = ["10.1.0.0/16"]
create_s3_gateway_endpoint = true
