output "log_group_name" {
  description = "CloudWatch Log Group name for OTMS application logs"
  value       = aws_cloudwatch_log_group.app.name
}

