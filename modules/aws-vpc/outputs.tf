output "vpc_id" {
  description = "ID of the VPC"
  value       = aws_vpc.main.id
}

output "vpc_cidr_block" {
  description = "Primary CIDR block of the VPC"
  value       = aws_vpc.main.cidr_block
}

output "internet_gateway_id" {
  description = "ID of the Internet Gateway"
  value       = aws_internet_gateway.igw.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs, in the same order as var.public_subnets"
  value       = [for cidr in var.public_subnets : aws_subnet.public[cidr].id]
}

output "private_subnet_ids" {
  description = "Private subnet IDs, in the same order as var.private_subnets"
  value       = [for cidr in var.private_subnets : aws_subnet.private[cidr].id]
}

output "public_route_table_id" {
  description = "ID of the shared public route table"
  value       = aws_route_table.public.id
}

output "private_route_table_ids" {
  description = "Private route table IDs keyed by AZ"
  value       = { for az, rt in aws_route_table.private : az => rt.id }
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs keyed by AZ (empty map when enable_nat is false)"
  value       = { for az, nat in aws_nat_gateway.nat : az => nat.id }
}

output "nat_public_ips" {
  description = "NAT Gateway public IPs keyed by AZ, useful for allow-listing egress"
  value       = { for az, eip in aws_eip.nat : az => eip.public_ip }
}

output "azs" {
  description = "Availability Zones the VPC was configured with"
  value       = var.azs
}
