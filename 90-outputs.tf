output "id" {
  description = "Target group ID"
  value       = aws_lb_target_group.this.id
}

output "arn" {
  description = "Target group ARN"
  value       = aws_lb_target_group.this.arn
}
