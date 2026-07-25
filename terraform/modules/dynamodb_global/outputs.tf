output "table_name" {
  description = "Name of the DynamoDB table (Same across both regions)"
  value       = aws_dynamodb_table.global_table.name
}

output "primary_table_arn" {
  description = "ARN of the primary region table"
  value       = aws_dynamodb_table.global_table.arn
}

output "primary_stream_arn" {
  description = "DynamoDB Stream ARN for CDC or Replication tracking"
  value       = aws_dynamodb_table.global_table.stream_arn
}