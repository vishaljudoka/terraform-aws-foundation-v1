# EC2 Module

A reusable module to instantiate a standard EC2 instance with flexible block devices and networking configuration.

## Usage

```hcl
module "app_server" {
  source = "../../modules/ec2"

  name                   = "app-server-prod"
  ami                    = "ami-0abcd12345"
  instance_type          = "t3.micro"
  subnet_id              = "subnet-12345"
  vpc_security_group_ids = ["sg-12345"]
  
  root_block_device = [
    {
      volume_type = "gp3"
      volume_size = 20
    }
  ]
}
```
