variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-2"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}

variable "project_name" {
  description = "Project identifier"
  type        = string
  default     = "retail-ecommerce"
}

variable "vpc_cidr" {
  description = "VPC IPv4 CIDR block"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs for two Availability Zones"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24"]

  validation {
    condition     = length(var.public_subnet_cidrs) == 2
    error_message = "Exactly two public subnet CIDRs are required."
  }
}

variable "private_subnet_cidrs" {
  description = "Private application subnet CIDRs for two Availability Zones"
  type        = list(string)
  default     = ["10.0.11.0/24", "10.0.12.0/24"]

  validation {
    condition     = length(var.private_subnet_cidrs) == 2
    error_message = "Exactly two private subnet CIDRs are required."
  }
}

variable "storefront_domain" {
  description = "Domain owned by you and served by the ALB."
  type        = string
  default     = "shop.lexyalonge.dev"
}

variable "enable_https" {
  description = "Enable only after publishing the ACM validation CNAME in the authoritative DNS provider."
  type        = bool
  default     = false
}

variable "waf_rate_limit" {
  description = "Maximum requests per source IP over a five-minute window."
  type        = number
  default     = 2000

  validation {
    condition     = var.waf_rate_limit >= 10 && floor(var.waf_rate_limit) == var.waf_rate_limit
    error_message = "The WAF rate limit must be a whole number of at least 10."
  }
}