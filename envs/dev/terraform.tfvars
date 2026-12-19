region = "us-east-1"
env    = "dev"

vpc_cidr = "10.0.0.0/16"

azs = [
  "us-east-1a",
  "us-east-1b"
]

public_subnets = [
  "10.0.1.0/24",
  "10.0.2.0/24"
]

private_subnets = [
  "10.0.11.0/24",
  "10.0.12.0/24"
]

# Dev: no NAT (hourly + data cost). The free S3 endpoint still gives private subnets S3 access:
enable_nat         = false
single_nat_gateway = true
gateway_endpoints  = ["s3"]

enable_flow_logs        = false
flow_log_retention_days = 14

tags = {
  Project = "terraform-aws-vpc"
}
