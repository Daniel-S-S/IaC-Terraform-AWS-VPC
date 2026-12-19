region = "us-east-1"
env    = "stage"

vpc_cidr = "10.1.0.0/16"

azs = [
  "us-east-1a",
  "us-east-1b"
]

public_subnets = [
  "10.1.1.0/24",
  "10.1.2.0/24"
]

private_subnets = [
  "10.1.11.0/24",
  "10.1.12.0/24"
]

# Stage: one shared NAT keeps cost down while still exercising the NAT path:
enable_nat         = true
single_nat_gateway = true
gateway_endpoints  = ["s3", "dynamodb"]

enable_flow_logs        = true
flow_log_retention_days = 30

tags = {
  Project = "terraform-aws-vpc"
}
