output "endpoints_sg_id" {
  description = "The ID of the security group allowing access to the endpoints"
  value       = module.vpc_endpoints.endpoints_sg_id
}
