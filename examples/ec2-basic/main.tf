module "ec2" {
  source = "../../modules/ec2"

  name                   = "example-instance"
  ami                    = "ami-0c55b159cbfafe1f0" # Example Amazon Linux 2 AMI
  instance_type          = "t3.micro"
  subnet_id              = "subnet-12345" # Replace with actual Subnet ID
  vpc_security_group_ids = ["sg-12345"]   # Replace with actual SG ID
  
  root_block_device = [
    {
      volume_size = 30
      volume_type = "gp3"
    }
  ]
}
