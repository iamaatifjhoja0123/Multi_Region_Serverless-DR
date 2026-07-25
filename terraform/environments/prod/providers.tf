terraform {
  # Locking the terraform version for stability
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30" # Standard practice to lock major.minor version
    }
  }

  # Production environment mein state S3 mein hoti hai. 
  # Abhi local chalane ke liye isko comment rakha hai.
  # backend "s3" {
  #   bucket         = "my-terraform-state-dr-project"
  #   key            = "prod/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-locks"
  # }
}

# Primary Region (us-east-1)
provider "aws" {
  alias  = "primary"
  region = var.primary_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Role        = "Active"
    }
  }
}

# Secondary/DR Region (eu-west-1)
provider "aws" {
  alias  = "secondary"
  region = var.secondary_region

  default_tags {
    tags = {
      Environment = var.environment
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Role        = "Standby"
    }
  }
}