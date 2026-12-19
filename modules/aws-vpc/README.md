<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.9.0 |
| aws | ~> 6.0 |

## Resources

| Name | Type |
|------|------|
| [aws_cloudwatch_log_group.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudwatch_log_group) | resource |
| [aws_default_route_table.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/default_route_table) | resource |
| [aws_default_security_group.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/default_security_group) | resource |
| [aws_eip.nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip) | resource |
| [aws_flow_log.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/flow_log) | resource |
| [aws_iam_role.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_internet_gateway.igw](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway) | resource |
| [aws_nat_gateway.nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway) | resource |
| [aws_route.private_nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.public_internet](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route_table.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table_association.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_route_table_association.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_subnet.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_subnet.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_vpc.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc) | resource |
| [aws_vpc_endpoint.gateway](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_endpoint) | resource |
| [aws_iam_policy_document.flow_logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.flow_logs_assume](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| azs | List of AZs to spread subnets across. | `list(string)` | n/a | yes |
| env | Environment name used for resource naming and tags (dev, stage, prod). | `string` | n/a | yes |
| private\_subnets | List of IPv4 CIDR blocks for private subnets. | `list(string)` | n/a | yes |
| public\_subnets | List of IPv4 CIDR blocks for public subnets. | `list(string)` | n/a | yes |
| vpc\_cidr | Primary IPv4 CIDR block for the VPC. | `string` | n/a | yes |
| enable\_flow\_logs | Create VPC Flow Logs (all traffic) delivered to a CloudWatch Logs group. | `bool` | `false` | no |
| enable\_nat | Whether to provision NAT Gateway(s) for private subnet outbound internet access. | `bool` | `false` | no |
| flow\_log\_retention\_days | Retention in days for the flow log group (must be a value CloudWatch Logs supports). | `number` | `30` | no |
| gateway\_endpoints | Gateway VPC endpoints to create. Allowed values: s3, dynamodb. | `set(string)` | <pre>[<br/>  "s3"<br/>]</pre> | no |
| map\_public\_ip\_on\_launch | Auto-assign public IPs to instances launched in public subnets. | `bool` | `true` | no |
| private\_subnet\_tags | Additional tags applied only to private subnets. | `map(string)` | `{}` | no |
| public\_subnet\_tags | Additional tags applied only to public subnets. | `map(string)` | `{}` | no |
| single\_nat\_gateway | Use a single shared NAT Gateway instead of one per AZ. Only applies when enable\_nat is true. | `bool` | `true` | no |
| tags | Common tags applied to all resources. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| azs | Availability Zones the VPC was configured with |
| internet\_gateway\_id | ID of the Internet Gateway |
| nat\_gateway\_ids | NAT Gateway IDs keyed by AZ (empty map when enable\_nat is false) |
| nat\_public\_ips | NAT Gateway public IPs keyed by AZ, useful for allow-listing egress |
| private\_route\_table\_ids | Private route table IDs keyed by AZ |
| private\_subnet\_ids | Private subnet IDs, in the same order as var.private\_subnets |
| public\_route\_table\_id | ID of the shared public route table |
| public\_subnet\_ids | Public subnet IDs, in the same order as var.public\_subnets |
| vpc\_cidr\_block | Primary CIDR block of the VPC |
| vpc\_id | ID of the VPC |
<!-- END_TF_DOCS -->