output "global_dns_name" {
  description = "The highly available Global API endpoint"
  value       = "https://${var.api_subdomain}"
}

output "arc_cluster_arn" {
  description = "ARN of the ARC Cluster"
  value       = aws_route53recoverycontrolconfig_cluster.dr_cluster.arn
}

output "arc_cluster_endpoints" {
  description = "The 5 regional endpoints to interact with the ARC cluster"
  value       = aws_route53recoverycontrolconfig_cluster.dr_cluster.cluster_endpoints
}

output "primary_health_check_id" {
  description = "ID of the Route53 Health Check monitoring the Primary region"
  value       = aws_route53_health_check.primary_health.id
}