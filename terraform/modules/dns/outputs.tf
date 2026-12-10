output "fqdn" {
  description = "Configured Route 53 FQDN (empty if DNS record was skipped)"
  value       = length(aws_route53_record.alb_alias) > 0 ? aws_route53_record.alb_alias[0].fqdn : ""
}

