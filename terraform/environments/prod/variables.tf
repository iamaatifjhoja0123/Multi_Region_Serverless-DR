variable "environment" {
  description = "Deployment environment (e.g., prod, staging)"
  type        = string
  
  validation {
    condition     = contains(["prod", "staging", "dev"], var.environment)
    error_message = "Environment must be either prod, staging, or dev."
  }
}

variable "project_name" {
  description = "Name of the project used for resource prefixing"
  type        = string
}

variable "primary_region" {
  description = "AWS region for primary active traffic"
  type        = string
}

variable "secondary_region" {
  description = "AWS region for disaster recovery (DR)"
  type        = string
}

variable "domain_name" {
  description = "The root domain name hosted in Route 53 (e.g., myapp.com)"
  type        = string
}

variable "api_subdomain" {
  description = "Subdomain for the API gateway endpoint (e.g., api.myapp.com)"
  type        = string
}