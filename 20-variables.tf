variable "name" {
  description = "Name of the target group"
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9-_]+$", var.name))
    error_message = "name may only contain letters, digits, hyphens, or underscores"
  }
  nullable = false
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string

  validation {
    condition     = can(regex("^vpc-[0-9a-fA-F]{8,}$", var.vpc_id))
    error_message = "vpc_id format must match vpc-xxxxxxxx or vpc-xxxxxxxxxxxxxxxx"
  }
  nullable = false
}

variable "target" {
  description = "Target connection settings"

  type = object({
    port     = optional(number, 80)
    protocol = optional(string, "HTTP")
    type     = optional(string, "ip")

    stickiness = optional(object({
      enable = optional(bool, false)
      type   = optional(string, "lb_cookie")
    }), {})
  })

  default = {}

  validation {
    condition     = contains(["HTTP", "HTTPS", "TCP", "TLS"], coalesce(var.target.protocol, "HTTP"))
    error_message = "target.protocol must be HTTP, HTTPS, TCP, or TLS"
  }

  validation {
    condition     = var.target.port >= 1 && var.target.port <= 65535
    error_message = "target.port must be 1-65535"
  }

  validation {
    condition     = contains(["ip", "instance", "lambda"], var.target.type)
    error_message = "target.type must be one of ip, instance, or lambda"
  }
  nullable = false
}

variable "health_check" {
  description = "Target health check settings"

  type = object({
    path          = optional(string, "/health")
    interval      = optional(number, 5)
    timeout       = optional(number, 3)
    success_codes = optional(string, "200")

    threshold = optional(object({
      healthy   = optional(number, 2)
      unhealthy = optional(number, 2)
    }), {})
  })

  default  = {}
  nullable = false
}

variable "delay" {
  description = "Target deregistration and start-up delay times (in seconds)"

  type = object({
    deregistration = optional(number, 300)
    slow_start     = optional(number, 0)
  })

  default = {}

  validation {
    condition     = coalesce(var.delay.deregistration, 300) >= 0 && coalesce(var.delay.slow_start, 0) >= 0
    error_message = "delay values must be 0 or greater"
  }
  nullable = false
}

variable "additional_tags" {
  description = "Map of additional tags to create on all resources"
  type        = map(string)
  default     = {}
  nullable    = false
}
