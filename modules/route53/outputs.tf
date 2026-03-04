# modules/route53/outputs.tf

output "zone_ids" {
  description = "Map of zone IDs keyed by domain name"
  value       = { for k, v in module.dns : k => v.id }
}

output "zone_arns" {
  description = "Map of zone ARNs keyed by domain name"
  value       = { for k, v in module.dns : k => v.arn }
}

output "name_servers" {
  description = "Map of name servers keyed by domain name"
  value       = { for k, v in module.dns : k => v.name_servers }
}
