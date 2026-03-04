output "security_group_ids" {
  description = "Map of security group IDs keyed by security group name"
  value       = { for k, v in module.sgs : k => v.security_group_id }
}

output "security_group_arns" {
  description = "Map of security group ARNs keyed by security group name"
  value       = { for k, v in module.sgs : k => v.security_group_arn }
}

output "security_group_names" {
  description = "Map of security group names keyed by security group name"
  value       = { for k, v in module.sgs : k => v.security_group_name }
}
