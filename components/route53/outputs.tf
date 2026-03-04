# components/route53/outputs.tf

output "zone_ids" {
  description = "Map of zone IDs keyed by domain name"
  value       = module.dns.zone_ids
}

output "zone_arns" {
  description = "Map of zone ARNs keyed by domain name"
  value       = module.dns.zone_arns
}

output "name_servers" {
  description = "Map of name servers keyed by domain name"
  value       = module.dns.name_servers
}
