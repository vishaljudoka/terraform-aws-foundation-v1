variable "name_prefix" {
  description = "Prefix used for naming resources"
  type        = string
}

variable "vpc_id" {
  description = "The VPC ID where to deploy the endpoints"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs where to place the interface endpoints"
  type        = list(string)
}

variable "allowed_cidrs" {
  description = "List of CIDR blocks allowed to access the endpoints via HTTPS"
  type        = list(string)
  default     = []
}

variable "create_s3_gateway_endpoint" {
  description = "Whether to create an S3 gateway endpoint"
  type        = bool
  default     = false
}

variable "route_table_ids" {
  description = "List of route table IDs to associate with the S3 gateway endpoint"
  type        = list(string)
  default     = []
}

variable "tags" {
  description = "Tags for resources"
  type        = map(string)
  default     = {}
}
