output "instance_ids" {
  description = "Map of instance IDs keyed by name"
  value       = { for k, v in module.instances : k => v.id }
}

output "private_ips" {
  description = "Map of private IPs keyed by name"
  value       = { for k, v in module.instances : k => v.private_ip }
}
