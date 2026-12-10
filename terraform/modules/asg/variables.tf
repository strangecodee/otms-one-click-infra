variable "name_prefix" {
  description = "Prefix for resource naming (e.g. dev-otms)"
  type        = string
}

variable "service_name" {
  description = "OTMS service name (frontend, employee, attendance, salary, notification)"
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs where ASG instances are launched"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security group ID for this service"
  type        = string
}

variable "target_group_arn" {
  description = "Optional ALB Target Group ARN to attach to this ASG (empty for background workers)"
  type        = string
  default     = ""
}

variable "instance_profile_name" {
  description = "IAM instance profile name (with SSM + CloudWatch permissions)"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for EBS volume encryption"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.small"
}

variable "min_size" {
  description = "Minimum number of instances in the ASG"
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of instances in the ASG"
  type        = number
  default     = 4
}

variable "desired_capacity" {
  description = "Desired number of instances in the ASG"
  type        = number
  default     = 2
}

variable "ami_id" {
  description = "Optional custom AMI ID. If empty, uses latest Ubuntu 22.04 LTS."
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}

