output "alb_sg_id" {
  description = "ALB security group ID"
  value       = aws_security_group.alb.id
}

output "app_sg_ids" {
  description = "Map of service name to security group ID (frontend, employee, attendance, salary, notification)"
  value       = { for k, sg in aws_security_group.app : k => sg.id }
}

output "postgres_sg_id" {
  description = "PostgreSQL security group ID"
  value       = aws_security_group.postgres.id
}

output "redis_sg_id" {
  description = "Redis security group ID"
  value       = aws_security_group.redis.id
}

output "scylladb_sg_id" {
  description = "ScyllaDB security group ID"
  value       = aws_security_group.scylladb.id
}

