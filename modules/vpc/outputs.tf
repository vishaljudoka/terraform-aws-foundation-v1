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
  value       = module.vpc.public_subnets
}

output "private_subnet_ids" {
  description = "List of IDs of private subnets"
  value       = module.vpc.private_subnets
}

output "nat_gateway_ids" {
  description = "List of NAT Gateway IDs"
  value       = module.vpc.natgw_ids
}

output "public_route_table_ids" {
  description = "List of IDs of public route tables"
  value       = module.vpc.public_route_table_ids
}

output "private_route_table_ids" {
  description = "List of IDs of private route tables"
  value       = module.vpc.private_route_table_ids
}

# Named subnet maps — keys use the AZ suffix e.g. "public-1a", "private-1b"
# var.azs is used directly since it's the same list we pass into the public module
output "public_subnet_map" {
  description = "Map of logical name to public subnet ID, e.g. { public-1a = subnet-xxx }"
  value = {
    for i, id in module.vpc.public_subnets :
    "public-${substr(var.azs[i], -2, 2)}" => id
  }
}

output "private_subnet_map" {
  description = "Map of logical name to private subnet ID, e.g. { private-1a = subnet-yyy }"
  value = {
    for i, id in module.vpc.private_subnets :
    "private-${substr(var.azs[i], -2, 2)}" => id
  }
}
