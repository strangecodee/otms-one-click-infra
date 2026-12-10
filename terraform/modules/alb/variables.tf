variable "name_prefix" {
  description = "Prefix for resource naming (e.g. dev-otms)"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs for the Multi-AZ ALB"
  type        = list(string)
}

variable "alb_sg_id" {
  description = "Security group ID for the ALB"
  type        = string
}

variable "acm_certificate_arn" {
  description = "Optional ACM certificate ARN for HTTPS (443). If empty, ALB serves HTTP (80) directly."
  type        = string
  default     = ""
}

variable "health_check_paths" {
  description = "Health check path per service"
  type        = map(string)
  default = {
    frontend   = "/"
    employee   = "/metrics"
    attendance = "/metrics"
    salary     = "/actuator/health"
  }
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}

