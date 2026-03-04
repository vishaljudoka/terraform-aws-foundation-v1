output "id" {
  description = "The ID of the instance"
  value       = module.ec2_instance.id
}

output "arn" {
  description = "The ARN of the instance"
  value       = module.ec2_instance.arn
}

output "public_ip" {
  description = "Public IP address assigned to the instance, if applicable"
  value       = module.ec2_instance.public_ip
}

output "private_ip" {
  description = "Private IP address assigned to the instance"
  value       = module.ec2_instance.private_ip
}
