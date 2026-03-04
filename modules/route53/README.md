# Route53 Module

A pure Terraform module to create a Route53 Hosted Zone and manage multiple DNS records inside it.

## Usage

```hcl
module "dns" {
  source = "../../modules/route53"

  zone_name = "example.com"
  
  records = [
    {
      name    = "www"
      type    = "A"
      ttl     = 300
      records = ["10.0.0.1"]
    },
    {
      name    = "mail"
      type    = "MX"
      ttl     = 3600
      records = ["10 mail.example.com"]
    }
  ]
}
```
