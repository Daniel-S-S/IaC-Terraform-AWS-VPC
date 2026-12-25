data "aws_region" "current" {}

locals {

  all_subnets = concat(var.public_subnets, var.private_subnets)

  # Compare each pair once (i < j). Two CIDRs overlap if they share a network
  # address once both are cut to the shorter (larger block) prefix.
  overlapping_subnets = [
    for p in setproduct(range(length(local.all_subnets)), range(length(local.all_subnets))) :
    "${local.all_subnets[p[0]]} and ${local.all_subnets[p[1]]}"
    if p[0] < p[1] && (
      cidrhost(format("%s/%d",
        split("/", local.all_subnets[p[0]])[0],
        min(tonumber(split("/", local.all_subnets[p[0]])[1]), tonumber(split("/", local.all_subnets[p[1]])[1]))
      ), 0)
      ==
      cidrhost(format("%s/%d",
        split("/", local.all_subnets[p[1]])[0],
        min(tonumber(split("/", local.all_subnets[p[0]])[1]), tonumber(split("/", local.all_subnets[p[1]])[1]))
      ), 0)
    )
  ]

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
