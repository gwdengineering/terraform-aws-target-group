# aws-target-group

Creates a load balancer target group with a health check.

## Usage

```hcl
module "target_group" {
  source = "git::https://gitlab.com/dalziel-engineering/automation/iac/modules/aws-target-group.git?ref=v0.1.0"

  name = # required
  vpc_id = # required
}
```

## Requirements

| Name | Version |
|---|---|
| OpenTofu / Terraform | >= 1.10.0, < 2.0.0 |
| AWS provider | ~> 6.0 |

## Resources

- `aws_lb_target_group.this`

## Inputs

| Name | Description | Type | Required |
|---|---|---|---|
| `name` | Name of the target group | `string` | yes |
| `vpc_id` | ID of the VPC | `string` | yes |
| `target` | Target connection settings | `object({` | no |
| `health_check` | Target health check settings | `object({` | no |
| `delay` | Target deregistration and start-up delay times (in seconds) | `object({` | no |
| `additional_tags` | Map of additional tags to create on all resources | `map(string)` | no |

## Outputs

| Name | Description |
|---|---|
| `id` | Target group ID |
| `arn` | Target group ARN |

## Limitations

Provider configuration is supplied by the caller; this module declares its requirements
but configures no provider of its own.
