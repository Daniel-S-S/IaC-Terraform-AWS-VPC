provider "aws" {
  # AWS region where this environment's networking resources are provisioned:
  region = var.region
}

module "vpc" {
  # Reusable local VPC module shared across environments:
  source = "../../modules/aws-vpc"

  env             = var.env
  vpc_cidr        = var.vpc_cidr
  azs             = var.azs
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets

  enable_nat         = var.enable_nat
  single_nat_gateway = var.single_nat_gateway
  gateway_endpoints  = var.gateway_endpoints

  enable_flow_logs        = var.enable_flow_logs
  flow_log_retention_days = var.flow_log_retention_days

  tags = var.tags
}
