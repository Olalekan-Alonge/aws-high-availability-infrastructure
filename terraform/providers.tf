provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "Retail-Ecommerce"
      Environment = var.environment
      ManagedBy   = "Terraform"
    }
  }
}
