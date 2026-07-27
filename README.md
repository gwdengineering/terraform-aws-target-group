# aws-target-group

Creates one load balancer target group with a health check, optional
stickiness, and deregistration and slow-start delays. Targets are not
registered here, and no listener rule is created.

## Usage

```hcl
module "api_target_group" {
  source = "git::https://gitlab.com/dalziel-engineering/automation/iac/modules/aws-target-group.git?ref=v0.2.0"

  name   = "checkout-api"
  vpc_id = "vpc-0123456789abcdef0"

  target = {
    port     = 8080
    protocol = "HTTP"
    type     = "ip"
  }

  health_check = {
    path          = "/healthz"
    interval      = 15
    timeout       = 5
    success_codes = "200-299"
  }
}
```

With stickiness and a longer deregistration delay:

```hcl
module "web_target_group" {
  source = "git::https://gitlab.com/dalziel-engineering/automation/iac/modules/aws-target-group.git?ref=v0.2.0"

  name   = "web"
  vpc_id = "vpc-0123456789abcdef0"

  target = {
    port     = 443
    protocol = "HTTPS"
    type     = "instance"

    stickiness = {
      enable = true
      type   = "lb_cookie"
    }
  }

  delay = {
    deregistration = 60
    slow_start     = 30
  }

  additional_tags = {
    Environment = "production"
  }
}
```

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| terraform | >= 1.10.0, < 2.0.0 |
| aws | ~> 6.0 |

## Providers

| Name | Version |
|------|---------|
| aws | ~> 6.0 |

## Modules

No modules.

## Resources

- [`aws_lb_target_group.this`](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group)

## Data Sources

This module reads no data sources.

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| additional_tags | Map of additional tags to create on all resources | `map(string)` | `{}` | no |
| delay | Target deregistration and start-up delay times (in seconds) | <pre>object({<br/>    deregistration = optional(number, 300)<br/>    slow_start     = optional(number, 0)<br/>  })</pre> | `{}` | no |
| health_check | Target health check settings | <pre>object({<br/>    path          = optional(string, "/health")<br/>    interval      = optional(number, 5)<br/>    timeout       = optional(number, 3)<br/>    success_codes = optional(string, "200")<br/><br/>    threshold = optional(object({<br/>      healthy   = optional(number, 2)<br/>      unhealthy = optional(number, 2)<br/>    }), {})<br/>  })</pre> | `{}` | no |
| name | Name of the target group | `string` | n/a | yes |
| target | Target connection settings | <pre>object({<br/>    port     = optional(number, 80)<br/>    protocol = optional(string, "HTTP")<br/>    type     = optional(string, "ip")<br/><br/>    stickiness = optional(object({<br/>      enable = optional(bool, false)<br/>      type   = optional(string, "lb_cookie")<br/>    }), {})<br/>  })</pre> | `{}` | no |
| vpc_id | ID of the VPC | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| arn | Target group ARN |
| id | Target group ID |
<!-- END_TF_DOCS -->

## Input Detail

### `target`

Connection settings for the group. Every attribute has a default, so the whole
object may be omitted.

| Attribute            | Description                                              | Default     |
|----------------------|----------------------------------------------------------|-------------|
| `port`               | Port the targets listen on, 1 to 65535                    | `80`        |
| `protocol`           | `HTTP`, `HTTPS`, `TCP`, or `TLS`                          | `"HTTP"`    |
| `type`               | `ip`, `instance`, or `lambda`                             | `"ip"`      |
| `stickiness.enable`  | Turns stickiness on                                       | `false`     |
| `stickiness.type`    | `lb_cookie` or `app_cookie` for HTTP, `source_ip` for TCP | `"lb_cookie"` |

### `health_check`

| Attribute             | Description                                                   | Default     |
|-----------------------|---------------------------------------------------------------|-------------|
| `path`                | Request path. HTTP and HTTPS only                              | `"/health"` |
| `interval`            | Seconds between checks                                         | `5`         |
| `timeout`             | Seconds before a check is treated as failed                    | `3`         |
| `success_codes`       | Matcher, such as `200` or `200-299`. HTTP and HTTPS only       | `"200"`     |
| `threshold.healthy`   | Consecutive passes before a target is marked healthy           | `2`         |
| `threshold.unhealthy` | Consecutive failures before a target is marked unhealthy       | `2`         |

### `delay`

| Attribute        | Description                                                        | Default |
|------------------|--------------------------------------------------------------------|---------|
| `deregistration` | Seconds the load balancer waits before deregistering a target       | `300`   |
| `slow_start`     | Seconds a new target spends ramping up. `0` disables slow start     | `0`     |

## Behaviour

- `health_check.path` and `health_check.success_codes` are applied only when
  `target.protocol` is `HTTP` or `HTTPS`. For `TCP` and `TLS` both are set to
  null and the values a caller passed are silently dropped.
- The `stickiness` block is always written, with `enabled` false by default.
- Tags are `managed-by = "terraform"`, then `resource-type = "lb-target-group"`,
  then `additional_tags`. A caller can override either house tag by setting the
  same key.
- `name` forces replacement. Renaming a target group destroys it, which fails
  while a listener or listener rule still forwards to it.

## Limitations

- One target group per module call. Target registration
  (`aws_lb_target_group_attachment`) and listener rules are out of scope.
- `name` is validated against `^[A-Za-z0-9-_]+$` with no length bound, but AWS
  allows only letters, digits, and hyphens, at most 32 characters, and not
  beginning or ending with a hyphen. A name containing an underscore, or longer
  than 32 characters, passes validation and then fails at apply.
- `target.type = "lambda"` passes validation, but the module always sets `port`,
  `protocol`, and `vpc_id`, which AWS rejects for a Lambda target group. Lambda
  targets are effectively unsupported.
- `stickiness.type` defaults to `lb_cookie`, which is valid only for HTTP and
  HTTPS. A `TCP` or `TLS` group turning stickiness on must set `source_ip`.
- `protocol_version` is not exposed, so HTTP/2 and gRPC target groups cannot be
  expressed.
- The health check protocol always follows `target.protocol`. Health checking a
  TCP target group over HTTP is not possible here.

## Examples

This module ships no `example/` directory. See [Usage](#usage) above.
