resource "aws_vpc" "main" {
  # Core VPC with DNS resolution and hostnames enabled for internal/AWS service DNS:
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true

  tags = merge(local.tags, {
    Name = "${var.env}-vpc"
  })

  lifecycle {

    precondition {
      condition     = length(local.overlapping_subnets) == 0
      error_message = "Overlapping subnet CIDRs: ${join(", ", local.overlapping_subnets)}"
    }

    # Cross-variable checks: fail at plan time with a clear message instead of an AWS API error.
    precondition {
      condition = alltrue([
        for c in concat(var.public_subnets, var.private_subnets) :
        tonumber(split("/", c)[1]) >= local.vpc_prefix_length &&
        cidrhost(format("%s/%d", split("/", c)[0], local.vpc_prefix_length), 0) == local.vpc_network_address
      ])
      error_message = "Every public and private subnet CIDR must fall inside vpc_cidr."
    }

    precondition {
      condition     = length(distinct(concat(var.public_subnets, var.private_subnets))) == length(var.public_subnets) + length(var.private_subnets)
      error_message = "Subnet CIDRs must be unique across public_subnets and private_subnets."
    }

    precondition {
      condition     = !var.enable_nat || length(var.public_subnets) > 0
      error_message = "enable_nat requires at least one public subnet to host the NAT Gateway."
    }

    precondition {
      condition     = !var.enable_nat || var.single_nat_gateway || alltrue([for az in local.private_azs : contains(local.public_azs, az)])
      error_message = "With one NAT Gateway per AZ (single_nat_gateway = false), every AZ that has a private subnet must also have a public subnet."
    }
  }
}

resource "aws_internet_gateway" "igw" {
  # Internet Gateway allowing public subnets to reach the internet:
  vpc_id = aws_vpc.main.id

  tags = merge(local.tags, {
    Name = "${var.env}-igw"
  })
}

resource "aws_default_security_group" "default" {
  # Adopt the VPC's default SG and strip all rules (no ingress/egress blocks),
  # so nothing can accidentally rely on it. Workloads must use their own SGs:
  vpc_id = aws_vpc.main.id

  tags = merge(local.tags, {
    Name = "${var.env}-default-sg-unused"
  })
}

resource "aws_default_route_table" "default" {
  # Adopt the main route table with no routes. Every subnet has an explicit association,
  # so a subnet added without one would have no internet path instead of an accidental one:
  default_route_table_id = aws_vpc.main.default_route_table_id

  tags = merge(local.tags, {
    Name = "${var.env}-default-rt-unused"
  })
}
