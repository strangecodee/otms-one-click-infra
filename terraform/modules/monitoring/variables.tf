variable "name_prefix" {
  description = "Prefix for resource naming (e.g. dev-otms)"
  type        = string
}

variable "kms_key_arn" {
  description = "KMS key ARN for CloudWatch Log Group encryption"
  type        = string
}

variable "alb_arn_suffix" {
  description = "ALB ARN suffix for CloudWatch alarms"
  type        = string
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 14
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}

