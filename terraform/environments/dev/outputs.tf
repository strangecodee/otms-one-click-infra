output "alb_dns_name" {
  description = "ALB DNS name (use this if Route 53 domain is not configured)"
  value       = module.alb.alb_dns_name
}

output "app_fqdn" {
  description = "Route 53 FQDN (if configured)"
  value       = module.dns.fqdn
}

output "postgres_private_ips" {
  description = "Private IP(s) of PostgreSQL VM"
  value       = module.postgres.private_ips
}

output "redis_private_ips" {
  description = "Private IP(s) of Redis VM"
  value       = module.redis.private_ips
}

output "scylladb_private_ips" {
  description = "Private IPs of ScyllaDB HA nodes"
  value       = module.scylladb.private_ips
}

output "cloudwatch_log_group" {
  description = "CloudWatch Log Group name"
  value       = module.monitoring.log_group_name
}

