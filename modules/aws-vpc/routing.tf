resource "aws_route_table" "public" {
  # Shared route table for all public subnets:
  vpc_id = aws_vpc.main.id

  tags = merge(local.tags, {
    Name = "${var.env}-public-rt"
  })
}

resource "aws_route" "public_internet" {
  route_table_id         = aws_route_table.public.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.igw.id
}

resource "aws_route_table_association" "public" {
  for_each = aws_subnet.public

  subnet_id      = each.value.id
  route_table_id = aws_route_table.public.id
}

resource "aws_route_table" "private" {
  # One private route table per AZ so each AZ can use its own NAT Gateway:
  for_each = toset(local.private_azs)

  vpc_id = aws_vpc.main.id

  tags = merge(local.tags, {
    Name = "${var.env}-private-rt-${each.key}"
  })
}

resource "aws_route" "private_nat" {
  # Default route to the AZ-local NAT (or the shared NAT when single_nat_gateway = true):
  for_each = var.enable_nat ? toset(local.private_azs) : toset([])

  route_table_id         = aws_route_table.private[each.key].id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.nat[var.single_nat_gateway ? local.nat_azs[0] : each.key].id
}

resource "aws_route_table_association" "private" {
  for_each = aws_subnet.private

  subnet_id      = each.value.id
  route_table_id = aws_route_table.private[local.private_subnets[each.key].az].id
}
