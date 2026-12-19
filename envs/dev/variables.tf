variable "region" {
  description = "AWS region for this environment."
  type        = string
}

variable "env" {
  description = "Environment name used for resource naming and tags (dev, stage, prod)."
  type        = string

  validation {
    condition     = contains(["dev", "stage", "prod"], var.env)
    error_message = "env must be one of: dev, stage, prod."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "azs" {
  description = "List of AZs to spread subnets across."
  type        = list(string)
}

variable "public_subnets" {
  description = "List of public subnet CIDR blocks."
  type        = list(string)
}

variable "private_subnets" {
  description = "List of private subnet CIDR blocks."
  type        = list(string)
}

variable "enable_nat" {
  description = "Enable NAT Gateway(s) for private subnet egress."
  type        = bool
}

variable "single_nat_gateway" {
  description = "Share one NAT Gateway across AZs (cheaper) instead of one per AZ (HA)."
  type        = bool
}

variable "gateway_endpoints" {
  description = "Gateway VPC endpoints to create (s3, dynamodb)."
  type        = set(string)
}

variable "enable_flow_logs" {
  description = "Enable VPC Flow Logs to CloudWatch Logs."
  type        = bool
}

variable "flow_log_retention_days" {
  description = "Retention in days for the flow log group."
  type        = number
}

variable "tags" {
  description = "Extra tags applied to all resources."
  type        = map(string)
  default     = {}
}
