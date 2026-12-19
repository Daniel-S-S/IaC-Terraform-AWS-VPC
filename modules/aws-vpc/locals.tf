data "aws_region" "current" {}

locals {
  # Every resource gets these; caller-supplied tags win on conflicts.
  tags = merge(
    {
      Environment = var.env
      ManagedBy   = "terraform"
    },
    var.tags
  )

  # Used to check subnet containment without cidrcontains() (an OpenTofu-only function):
  # a subnet is inside the VPC if it is at least as specific as the VPC prefix and,
  # masked to the VPC prefix length, lands on the VPC's network address.
  vpc_prefix_length   = tonumber(split("/", var.vpc_cidr)[1])
  vpc_network_address = cidrhost(var.vpc_cidr, 0)

  # Subnets are keyed by CIDR so removing or adding one never shifts the others.
  # AZ assignment follows list order (round-robin over var.azs), so keep the order stable.
  public_subnets = {
    for i, cidr in var.public_subnets : cidr => {
      index = i
      az    = var.azs[i % length(var.azs)]
    }
  }

  private_subnets = {
    for i, cidr in var.private_subnets : cidr => {
      index = i
      az    = var.azs[i % length(var.azs)]
    }
  }

  # AZs actually used, in input order.
  public_azs  = distinct([for i, cidr in var.public_subnets : var.azs[i % length(var.azs)]])
  private_azs = distinct([for i, cidr in var.private_subnets : var.azs[i % length(var.azs)]])

  # AZs that get a NAT Gateway: none, the first public AZ only, or every public AZ.
  nat_azs = !var.enable_nat ? [] : (
    var.single_nat_gateway
    ? slice(local.public_azs, 0, min(1, length(local.public_azs)))
    : local.public_azs
  )

  # Which public subnet hosts the NAT Gateway of each NAT AZ.
  nat_subnet_by_az = {
    for az in local.nat_azs : az => [for cidr, s in local.public_subnets : cidr if s.az == az][0]
  }
}
