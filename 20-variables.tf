variable "name" {
  description = "Name of the target group"
  type        = string

  nullable = false

  validation {
    condition     = can(regex("^[A-Za-z0-9-_]+$", var.name))
    error_message = "name must contain only letters, digits, hyphens, or underscores."
  }
}

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string

  nullable = false

  validation {
    condition     = can(regex("^vpc-[0-9a-fA-F]{8,}$", var.vpc_id))
    error_message = "vpc_id must be a valid VPC ID."
  }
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

  nullable = false

  validation {
    condition     = contains(["HTTP", "HTTPS", "TCP", "TLS"], coalesce(var.target.protocol, "HTTP"))
    error_message = "target.protocol must be one of HTTP, HTTPS, TCP, or TLS."
  }

  validation {
    condition     = var.target.port >= 1 && var.target.port <= 65535
    error_message = "target.port must be between 1 and 65535."
  }

  validation {
    condition     = contains(["ip", "instance", "lambda"], var.target.type)
    error_message = "target.type must be one of ip, instance, or lambda."
  }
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

  nullable = false

  validation {
    condition     = coalesce(var.delay.deregistration, 300) >= 0 && coalesce(var.delay.slow_start, 0) >= 0
    error_message = "delay values must be 0 or greater."
  }
}

variable "additional_tags" {
  description = "Map of additional tags to create on all resources"
  type        = map(string)
  default     = {}
  nullable    = false
}
