resource "aws_eip" "nat" {
  # One Elastic IP per NAT Gateway (none when enable_nat = false):
  for_each = toset(local.nat_azs)

  domain = "vpc"

  tags = merge(local.tags, {
    Name = "${var.env}-nat-eip-${each.key}"
  })
}

resource "aws_nat_gateway" "nat" {
  # One NAT per AZ for HA (single_nat_gateway = false) or a single shared NAT to save cost:
  for_each = toset(local.nat_azs)

  subnet_id     = aws_subnet.public[local.nat_subnet_by_az[each.key]].id
  allocation_id = aws_eip.nat[each.key].id

  # Ensure the IGW is attached before provisioning/destroying the NAT Gateway:
  depends_on = [aws_internet_gateway.igw]

  tags = merge(local.tags, {
    Name = "${var.env}-nat-gw-${each.key}"
  })
}
