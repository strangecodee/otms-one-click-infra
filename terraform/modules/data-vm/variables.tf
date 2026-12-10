variable "name_prefix" {
  description = "Prefix for resource naming (e.g. dev-otms)"
  type        = string
}

variable "service_name" {
  description = "Data service name (postgres, redis, scylladb)"
  type        = string
}

variable "subnet_ids" {
  description = "Private Data subnet IDs (A3, B3)"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group ID for this data service"
  type        = string
}

variable "instance_profile_name" {
  description = "IAM instance profile name (with SSM + CloudWatch permissions)"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for EBS volume encryption"
  type        = string
}

variable "node_count" {
  description = "Number of EC2 nodes to launch across Data subnets"
  type        = number
  default     = 1
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "data_volume_gb" {
  description = "Optional extra EBS gp3 data volume size in GB (0 to skip)"
  type        = number
  default     = 0
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}

