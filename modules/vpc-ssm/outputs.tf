output "endpoints_sg_id" {
  description = "The ID of the security group allowing access to the endpoints"
  value       = aws_security_group.endpoints.id
}
