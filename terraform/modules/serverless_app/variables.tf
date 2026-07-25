variable "app_name" {
  description = "Unique identifier for the API and Lambda deployment"
  type        = string
}

variable "table_name" {
  description = "Name of the global DynamoDB table to grant access to"
  type        = string
}