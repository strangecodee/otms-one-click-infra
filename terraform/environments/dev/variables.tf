variable "aws_region" {
  description = "AWS region (Mumbai)"
  type        = string
  default     = "ap-south-1"
}

variable "environment" {
  description = "Deployment environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project identifier"
  type        = string
  default     = "otms"
}

variable "single_nat_gateway" {
  description = "Set true in dev to save NAT Gateway cost; false for Multi-AZ NAT HA"
  type        = bool
  default     = false
}

variable "ansible_ssm_bucket_name" {
  description = "S3 bucket name from bootstrap output for Ansible SSM file transfers"
  type        = string
  default     = ""
}

variable "acm_certificate_arn" {
  description = "Optional ACM certificate ARN for HTTPS on ALB"
  type        = string
  default     = ""
}

variable "hosted_zone_id" {
  description = "Optional Route 53 Hosted Zone ID"
  type        = string
  default     = ""
}

variable "domain_name" {
  description = "Optional FQDN for Route 53 Alias record"
  type        = string
  default     = ""
}

variable "app_instance_type" {
  description = "EC2 instance type for Frontend & Backend ASGs"
  type        = string
  default     = "t3.small"
}

variable "data_vm_instance_type" {
  description = "EC2 instance type for PostgreSQL & Redis VMs"
  type        = string
  default     = "t3.small"
}

variable "scylladb_instance_type" {
  description = "EC2 instance type for ScyllaDB nodes"
  type        = string
  default     = "t3.medium"
}

variable "scylladb_node_count" {
  description = "Number of ScyllaDB nodes across Private Data subnets"
  type        = number
  default     = 2
}

