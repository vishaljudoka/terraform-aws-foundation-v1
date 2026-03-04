output "vpc_id" {
  description = "The ID of the VPC"
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "List of IDs of public subnets"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "List of IDs of private subnets"
  value       = module.vpc.private_subnet_ids
}

output "nat_gateway_ids" {
  description = "List of NAT Gateway IDs"
  value       = module.vpc.nat_gateway_ids
}

output "public_subnet_map" {
  description = "Map of logical name to public subnet ID, e.g. { public-1a = subnet-xxx }"
  value       = module.vpc.public_subnet_map
}

output "private_subnet_map" {
  description = "Map of logical name to private subnet ID, e.g. { private-1a = subnet-yyy }"
  value       = module.vpc.private_subnet_map
}
