resource "aws_lb_target_group" "this" {
  name   = var.name
  vpc_id = var.vpc_id

  port        = var.target.port
  protocol    = var.target.protocol
  target_type = var.target.type

  stickiness {
    enabled = var.target.stickiness.enable
    type    = var.target.stickiness.type
  }

  deregistration_delay = var.delay.deregistration
  slow_start           = var.delay.slow_start

  health_check {
    interval            = var.health_check.interval
    timeout             = var.health_check.timeout
    healthy_threshold   = var.health_check.threshold.healthy
    unhealthy_threshold = var.health_check.threshold.unhealthy

    # only set path and matcher if using HTTP/HTTPS
    path    = contains(["HTTP", "HTTPS"], var.target.protocol) ? var.health_check.path : null
    matcher = contains(["HTTP", "HTTPS"], var.target.protocol) ? var.health_check.success_codes : null
  }

  tags = merge(
    local.default_tags,
    {
      Name          = var.name
      resource-type = "lb-target-group"
    },
    var.additional_tags
  )
}
