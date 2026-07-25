variable "domain_name" {
  description = "Root domain name managed in Route 53 (e.g., example.com)"
  type        = string
}

variable "api_subdomain" {
  description = "Subdomain for the global API (e.g., api.example.com)"
  type        = string
}

variable "primary_api_endpoint" {
  description = "The full HTTP API endpoint URL for the Primary region"
  type        = string
}

variable "secondary_api_endpoint" {
  description = "The full HTTP API endpoint URL for the Secondary (DR) region"
  type        = string
}