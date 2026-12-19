variable "env" {
  # Environment identifier used across VPC and resource naming:
  description = "Environment name used for resource naming and tags (dev, stage, prod)."
  type        = string

  validation {
    condition     = contains(["dev", "stage", "prod"], var.env)
    error_message = "env must be one of: dev, stage, prod."
  }
}

variable "vpc_cidr" {
  # Root IPv4 address pool for the entire VPC:
  description = "Primary IPv4 CIDR block for the VPC."
  type        = string

  validation {
    # Fail fast during plan if the CIDR format is invalid:
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block (10.0.0.0/16)."
  }
}

variable "azs" {
  # Availability Zones used to distribute subnets for high availability:
  description = "List of AZs to spread subnets across."
  type        = list(string)

  validation {
    condition     = length(var.azs) > 0 && length(distinct(var.azs)) == length(var.azs)
    error_message = "azs must contain at least one Availability Zone, with no duplicates."
  }
}

variable "public_subnets" {
  # Subnet CIDRs routed to an IGW for public-facing resources.
  # Assigned to AZs round-robin in list order; keep the order stable:
  description = "List of IPv4 CIDR blocks for public subnets."
  type        = list(string)

  validation {
    condition     = alltrue([for cidr in var.public_subnets : can(cidrnetmask(cidr))])
    error_message = "All entries in public_subnets must be valid IPv4 CIDR blocks."
  }
}

variable "private_subnets" {
  # Subnet CIDRs isolated from direct inbound internet traffic.
  # Assigned to AZs round-robin in list order; keep the order stable:
  description = "List of IPv4 CIDR blocks for private subnets."
  type        = list(string)

  validation {
    condition     = alltrue([for cidr in var.private_subnets : can(cidrnetmask(cidr))])
    error_message = "All entries in private_subnets must be valid IPv4 CIDR blocks."
  }
}

variable "enable_nat" {
  # Toggle for outbound-only internet access from private subnets:
  description = "Whether to provision NAT Gateway(s) for private subnet outbound internet access."
  type        = bool
  default     = false
}

variable "single_nat_gateway" {
  # true = one shared NAT (cheapest, single-AZ failure domain); false = one NAT per AZ (HA, recommended for prod):
  description = "Use a single shared NAT Gateway instead of one per AZ. Only applies when enable_nat is true."
  type        = bool
  default     = true
}

variable "map_public_ip_on_launch" {
  # Set false if public subnets only host load balancers / NAT and instances should get IPs explicitly:
  description = "Auto-assign public IPs to instances launched in public subnets."
  type        = bool
  default     = true
}

variable "gateway_endpoints" {
  # Free gateway endpoints that keep S3/DynamoDB traffic off the NAT Gateway:
  description = "Gateway VPC endpoints to create. Allowed values: s3, dynamodb."
  type        = set(string)
  default     = ["s3"]

  validation {
    condition     = alltrue([for e in var.gateway_endpoints : contains(["s3", "dynamodb"], e)])
    error_message = "gateway_endpoints may only contain s3 and/or dynamodb."
  }
}

variable "enable_flow_logs" {
  # VPC Flow Logs to CloudWatch Logs for network troubleshooting and audit:
  description = "Create VPC Flow Logs (all traffic) delivered to a CloudWatch Logs group."
  type        = bool
  default     = false
}

variable "flow_log_retention_days" {
  description = "Retention in days for the flow log group (must be a value CloudWatch Logs supports)."
  type        = number
  default     = 30

  validation {
    condition     = contains([1, 3, 5, 7, 14, 30, 60, 90, 120, 150, 180, 365, 400, 545, 731, 1096, 1827, 2192, 2557, 2922, 3288, 3653], var.flow_log_retention_days)
    error_message = "flow_log_retention_days must be a retention value supported by CloudWatch Logs (e.g. 7, 14, 30, 90, 365)."
  }
}

variable "public_subnet_tags" {
  # Extra tags for public subnets, e.g. kubernetes.io/role/elb = "1" for EKS/ALB discovery:
  description = "Additional tags applied only to public subnets."
  type        = map(string)
  default     = {}
}

variable "private_subnet_tags" {
  # Extra tags for private subnets, e.g. kubernetes.io/role/internal-elb = "1":
  description = "Additional tags applied only to private subnets."
  type        = map(string)
  default     = {}
}

variable "tags" {
  # Metadata key-value pairs for billing, ownership, and tracking. Environment and ManagedBy are added automatically:
  description = "Common tags applied to all resources."
  type        = map(string)
  default     = {}
}
