variable "aws_region" {
  description = "AWS region for Terraform state backend"
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Project prefix for naming bootstrap resources"
  type        = string
  default     = "otms"
}

