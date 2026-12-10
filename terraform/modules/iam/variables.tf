variable "name_prefix" {
  description = "Prefix for resource naming (e.g. dev-otms)"
  type        = string
}

variable "ansible_ssm_bucket_name" {
  description = "Optional S3 bucket name used by Ansible AWS SSM plugin for file transfers"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}

