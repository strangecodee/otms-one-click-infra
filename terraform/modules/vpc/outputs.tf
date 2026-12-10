output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "VPC CIDR block"
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs (AZ-A, AZ-B)"
  value       = aws_subnet.public[*].id
}

output "frontend_subnet_ids" {
  description = "Private Frontend subnet IDs (A1, B1)"
  value       = aws_subnet.frontend[*].id
}

output "backend_subnet_ids" {
  description = "Private Backend subnet IDs (A2, B2)"
  value       = aws_subnet.backend[*].id
}

output "data_subnet_ids" {
  description = "Private Data subnet IDs (A3, B3)"
  value       = aws_subnet.data[*].id
}

