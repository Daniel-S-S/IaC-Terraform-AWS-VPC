region = "us-east-1"
env    = "prod"

vpc_cidr = "10.2.0.0/16"

azs = [
  "us-east-1a",
  "us-east-1b"
]

public_subnets = [
  "10.2.1.0/24",
  "10.2.2.0/24"
]

private_subnets = [
  "10.2.11.0/24",
  "10.2.12.0/24"
]

# Prod: one NAT per AZ so an AZ outage doesn't cut egress for the other AZ:
enable_nat         = true
single_nat_gateway = false
gateway_endpoints  = ["s3", "dynamodb"]

enable_flow_logs        = true
flow_log_retention_days = 90

tags = {
  Project = "terraform-aws-vpc"
}
