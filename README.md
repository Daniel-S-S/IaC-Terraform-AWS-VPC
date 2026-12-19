# terraform-aws-vpc

Reusable AWS VPC module with separate `dev`, `stage` and `prod` environments.

## What it creates

- VPC with DNS support and hostnames enabled
- Public and private subnets spread across Availability Zones
- Internet Gateway, public route table, and one private route table per AZ
- Optional NAT Gateways: one shared, or one per AZ
- Free S3 / DynamoDB gateway endpoints
- Optional VPC Flow Logs to CloudWatch Logs
- Default security group and main route table locked down (no rules or routes)

## Repository layout

```text
modules/aws-vpc/   Reusable VPC module
envs/dev/          Dev environment (own tfvars and state)
envs/stage/        Stage environment
envs/prod/         Prod environment
```

## Environments

| | dev | stage | prod |
|---|---|---|---|
| VPC CIDR | 10.0.0.0/16 | 10.1.0.0/16 | 10.2.0.0/16 |
| NAT Gateway | none | 1 shared | 1 per AZ |
| Gateway endpoints | s3 | s3, dynamodb | s3, dynamodb |
| Flow logs | off | on (30 days) | on (90 days) |

## Prerequisites

- Terraform >= 1.10
- AWS credentials with permission to manage VPC, EC2 networking, IAM roles and CloudWatch Logs
- Region defaults to `us-east-1` (set in each env's `terraform.tfvars`)

## Usage

```bash
cd envs/dev

# init: download providers and modules
terraform init

# validate: check syntax and internal consistency
terraform validate

# plan: preview changes
#   -out=tfplan : save the plan so apply runs exactly what you reviewed
terraform plan -out=tfplan

# apply: create the resources from the saved plan
terraform apply tfplan
```

`terraform.tfvars` in each env directory is loaded automatically.

### Using the module directly

```hcl
module "vpc" {
  source = "./modules/aws-vpc"

  env             = "dev"
  vpc_cidr        = "10.0.0.0/16"
  azs             = ["us-east-1a", "us-east-1b"]
  public_subnets  = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets = ["10.0.11.0/24", "10.0.12.0/24"]

  enable_nat         = true
  single_nat_gateway = false
}
```

## Module inputs & outputs

See [modules/aws-vpc/README.md](modules/aws-vpc/README.md) for the full list of inputs and outputs.

## Design notes

- **Subnet order matters.** Subnets are assigned to AZs round-robin in list order. Keep the lists stable.
- **NAT strategy.** Stage shares one NAT to save cost. Prod uses one per AZ so an AZ outage doesn't remove egress for the others.
- **Input checks.** The module fails at plan time if a subnet is outside the VPC CIDR, CIDRs overlap, or NAT is enabled without a public subnet.
- **Default NACL is untouched.** Security groups are the primary control.

## Cost notes

NAT Gateways cost an hourly fee plus per-GB processing, and are the main cost here. Dev has none. S3 and DynamoDB gateway endpoints are free and keep that traffic off the NAT.

## Roadmap

- [ ] Remote state backend (S3 with native locking)
- [ ] Larger private subnets and a third AZ in prod for EKS
- [ ] CI checks (`fmt`, `validate`, security scan)