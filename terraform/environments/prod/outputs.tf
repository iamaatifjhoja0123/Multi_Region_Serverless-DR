output "primary_api_endpoint" {
  description = "The API Gateway URL in the primary region"
  value       = module.primary_app.api_gateway_url
}

output "secondary_api_endpoint" {
  description = "The API Gateway URL in the secondary DR region"
  value       = module.secondary_app.api_gateway_url
}

output "global_dns_url" {
  description = "The global Route 53 endpoint that users hit (Failover enabled)"
  value       = "https://${var.api_subdomain}"
}

output "dynamodb_table_name" {
  description = "Name of the global DynamoDB table"
  value       = module.dynamodb_global.table_name
}