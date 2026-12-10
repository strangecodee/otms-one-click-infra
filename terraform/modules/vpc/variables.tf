variable "name_prefix" {
  description = "Prefix for resource naming (e.g. dev-otms)"
  type        = string
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "azs" {
  description = "List of two Availability Zones"
  type        = list(string)
  default     = ["ap-south-1a", "ap-south-1b"]
}

variable "public_subnet_cidrs" {
  description = "CIDRs for Public-A and Public-B subnets"
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "frontend_subnet_cidrs" {
  description = "CIDRs for Private-A1 and Private-B1 (Frontend) subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "backend_subnet_cidrs" {
  description = "CIDRs for Private-A2 and Private-B2 (Backend) subnets"
  type        = list(string)
  default     = ["10.0.20.0/24", "10.0.21.0/24"]
}

variable "data_subnet_cidrs" {
  description = "CIDRs for Private-A3 and Private-B3 (Data) subnets"
  type        = list(string)
  default     = ["10.0.30.0/24", "10.0.31.0/24"]
}

variable "single_nat_gateway" {
  description = "Use 1 NAT Gateway for cost savings (dev) or 2 NAT Gateways for Multi-AZ HA (prod)"
  type        = bool
  default     = false
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}

