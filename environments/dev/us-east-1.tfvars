aws_region   = "us-east-1"
environment  = "dev"
state_bucket = "dev-tf-state-123"
vpc_cidr    = "10.0.0.0/16"

azs             = ["us-east-1a", "us-east-1b"]
public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnets = ["10.0.11.0/24", "10.0.12.0/24"]

enable_nat_gateway = false # Set to true when private subnets need internet access
single_nat_gateway = true  # Keeps cost low when NAT is enabled (1 NAT GW shared across AZs)

tags = {
  Project     = "terraform-aws-foundation-v1"
  Environment = "dev"
}



# --- Security Groups (components/security_groups) ---
security_groups = {
  bastion = {
    description = "Admin access - SSH from within VPC only"
    ingress_rules = [
      { from_port = 22, to_port = 22, protocol = "tcp", cidr_blocks = ["10.0.0.0/16"] }
    ]
  }
  app = {
    description = "App tier"
    ingress_rules = [
      { from_port = 8443, to_port = 8443, protocol = "tcp", cidr_blocks = ["10.0.0.0/16"] },
      { from_port = 22, to_port = 22, protocol = "tcp", cidr_blocks = ["10.0.0.0/16"] }
    ]
  }
  db = {
    description = "Database"
    ingress_rules = [
      { from_port = 5432, to_port = 5432, protocol = "tcp", cidr_blocks = ["10.0.11.0/24", "10.0.12.0/24"] }
    ]
  }
}

# --- EC2 Instances (components/ec2) ---
# subnet_key resolution: "private-a", "private-b", "public-a", "public-b"
# Derived from AZ suffix of the subnets defined in azs variable above.
# Priority: subnet_id (raw) > subnet_key (named lookup) > auto-fallback (private-a, private-b...)
instances = {
  linux-01 = {
    instance_type = "t3.micro"
    subnet_key    = "private-1a"   # placed in private subnet us-east-1a
  }
  linux-02 = {
    instance_type = "t3.micro"
    subnet_key    = "private-1b"   # placed in private subnet us-east-1b
  }
}


# --- Route53 (components/route53) ---
zones = {
  "foundation.net" = {
    comment      = "Public zone"
    private_zone = false
    records = {
      mgmt = { type = "A", ttl = 300, records = ["10.0.11.50"] }
      dev  = { type = "A", ttl = 300, records = ["10.0.12.50"] }
    }
  }
  "foundation.com" = {
    comment      = "Private zone – VPC only"
    private_zone = true
    records = {
      mgmt = { type = "A", ttl = 300, records = ["10.0.11.50"] }
      dev  = { type = "A", ttl = 300, records = ["10.0.12.50"] }
    }
  }
}



# --- VPC-SSM Interface Endpoints (components/vpc-ssm) ---
allowed_cidrs              = ["10.0.0.0/16"]
create_s3_gateway_endpoint = true
