output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnet_ids
}

output "private_route_table_ids" {
  description = "Private route table IDs keyed by AZ"
  value       = module.vpc.private_route_table_ids
}

output "nat_public_ips" {
  description = "NAT Gateway public IPs keyed by AZ"
  value       = module.vpc.nat_public_ips
}
