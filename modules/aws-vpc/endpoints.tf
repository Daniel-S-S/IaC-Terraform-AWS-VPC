resource "aws_vpc_endpoint" "gateway" {
  # Gateway endpoints (S3, DynamoDB) are free and keep that traffic off the NAT Gateway:
  for_each = var.gateway_endpoints

  vpc_id            = aws_vpc.main.id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.${each.key}"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = concat([aws_route_table.public.id], [for rt in aws_route_table.private : rt.id])

  tags = merge(local.tags, {
    Name = "${var.env}-${each.key}-endpoint"
  })
}
