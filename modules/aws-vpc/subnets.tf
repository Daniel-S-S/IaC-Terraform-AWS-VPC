resource "aws_subnet" "public" {
  # Public subnets round-robined across AZs:
  for_each = local.public_subnets

  vpc_id                  = aws_vpc.main.id
  cidr_block              = each.key
  availability_zone       = each.value.az
  map_public_ip_on_launch = var.map_public_ip_on_launch

  tags = merge(
    local.tags,
    {
      Name = "${var.env}-public-${each.value.index + 1}-${each.value.az}"
      Tier = "public"
    },
    var.public_subnet_tags
  )
}

resource "aws_subnet" "private" {
  # Private subnets: no public IPs, no direct route to the IGW:
  for_each = local.private_subnets

  vpc_id            = aws_vpc.main.id
  cidr_block        = each.key
  availability_zone = each.value.az

  tags = merge(
    local.tags,
    {
      Name = "${var.env}-private-${each.value.index + 1}-${each.value.az}"
      Tier = "private"
    },
    var.private_subnet_tags
  )
}
