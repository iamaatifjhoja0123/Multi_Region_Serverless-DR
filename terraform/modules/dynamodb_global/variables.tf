variable "table_name" {
  description = "Name of the global DynamoDB table"
  type        = string
}

variable "primary_region" {
  description = "Primary region where the main table resource is provisioned"
  type        = string
}

variable "secondary_region" {
  description = "Secondary region for Global Table replication"
  type        = string
}

variable "billing_mode" {
  description = "DynamoDB billing mode (PAY_PER_REQUEST for serverless autoscaling)"
  type        = string
  default     = "PAY_PER_REQUEST"
}