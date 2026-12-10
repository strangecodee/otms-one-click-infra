variable "name_prefix" {
  description = "Prefix for resource naming (e.g. dev-otms)"
  type        = string
}

variable "alb_arn" {
  description = "ARN of the ALB to protect with AWS WAF"
  type        = string
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}

