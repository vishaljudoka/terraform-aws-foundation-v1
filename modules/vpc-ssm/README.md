# VPC-SSM Module

A reusable module to deploy Interface VPC Endpoints required for AWS Systems Manager (SSM) Session Manager connectivity without public internet access.

## Usage

```hcl
module "vpc_endpoints" {
  source = "../../modules/vpc-ssm"

  name_prefix                = "dev-app"
  vpc_id                     = "vpc-12345"
  subnet_ids                 = ["subnet-1111", "subnet-2222"]
  create_s3_gateway_endpoint = true
  route_table_ids            = ["rtb-12345"]
}
```
