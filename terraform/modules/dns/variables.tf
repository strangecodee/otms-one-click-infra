variable "hosted_zone_id" {
  description = "Route 53 Hosted Zone ID. Leave empty to skip DNS record creation."
  type        = string
  default     = ""
}

variable "domain_name" {
  description = "FQDN for the OTMS application (e.g. otms.example.com)"
  type        = string
  default     = ""
}

variable "alb_dns_name" {
  description = "ALB DNS name"
  type        = string
}

variable "alb_zone_id" {
  description = "ALB hosted zone ID"
  type        = string
}

