output "node_ids" {
  description = "EC2 instance IDs"
  value       = aws_instance.node[*].id
}

output "private_ips" {
  description = "Private IP addresses of the data VMs"
  value       = aws_instance.node[*].private_ip
}

