data "aws_route53_zone" "main" {
  name         = var.domain_name
  private_zone = false
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
  }
}

# -----------------------------------------------------------------------------
# ADVANCED STRING MANIPULATION FOR FQDN EXTRACTION
# -----------------------------------------------------------------------------
locals {
  # Regex to extract exactly the hostname from the API Gateway URLs
  # e.g., converts "https://abcd123.execute-api.us-east-1.amazonaws.com" -> "abcd123.execute-api.us-east-1.amazonaws.com"
  primary_fqdn   = replace(var.primary_api_endpoint, "/^https?://([^/]+).*/", "$1")
  secondary_fqdn = replace(var.secondary_api_endpoint, "/^https?://([^/]+).*/", "$1")
}

# Get the existing Route 53 Hosted Zone
# data "aws_route53_zone" "main" {
#   name         = var.domain_name
#   private_zone = false
# }

# -----------------------------------------------------------------------------
# ROUTE 53 ENDPOINT HEALTH CHECKS
# -----------------------------------------------------------------------------
resource "aws_route53_health_check" "primary_health" {
  type              = "HTTPS"
  fqdn              = local.primary_fqdn
  port              = 443
  resource_path     = "/health"
  failure_threshold = 3
  request_interval  = 30 # standard interval

  tags = {
    Name = "Primary-API-Gateway-HealthCheck"
  }
}

resource "aws_route53_health_check" "secondary_health" {
  type              = "HTTPS"
  fqdn              = local.secondary_fqdn
  port              = 443
  resource_path     = "/health"
  failure_threshold = 3
  request_interval  = 30

  tags = {
    Name = "Secondary-API-Gateway-HealthCheck"
  }
}

# -----------------------------------------------------------------------------
# AWS APPLICATION RECOVERY CONTROLLER (ARC) CLUSTER
# Note: ARC Cluster creation can take 5-10 minutes.
# -----------------------------------------------------------------------------
resource "aws_route53recoverycontrolconfig_cluster" "dr_cluster" {
  name = "multi-region-dr-cluster"
}

resource "aws_route53recoverycontrolconfig_control_panel" "main_panel" {
  name        = "global-routing-control-panel"
  cluster_arn = aws_route53recoverycontrolconfig_cluster.dr_cluster.arn
}

# Primary Routing Control (Default ON)
resource "aws_route53recoverycontrolconfig_routing_control" "primary_rc" {
  name              = "PrimaryRegionTraffic"
  cluster_arn       = aws_route53recoverycontrolconfig_cluster.dr_cluster.arn
  control_panel_arn = aws_route53recoverycontrolconfig_control_panel.main_panel.arn
}

# Secondary Routing Control (Default OFF in Active-Standby)
resource "aws_route53recoverycontrolconfig_routing_control" "secondary_rc" {
  name              = "SecondaryRegionTraffic"
  cluster_arn       = aws_route53recoverycontrolconfig_cluster.dr_cluster.arn
  control_panel_arn = aws_route53recoverycontrolconfig_control_panel.main_panel.arn
}

# Safety Rule: Ensure at least ONE region is always active to prevent complete blackout
resource "aws_route53recoverycontrolconfig_safety_rule" "at_least_one_active" {
  name              = "EnsureOneActiveRegion"
  control_panel_arn = aws_route53recoverycontrolconfig_control_panel.main_panel.arn
  
  # Wait period (in milliseconds) before evaluating rule state transitions
  wait_period_ms    = 5000

  rule_config {
    inverted  = false
    threshold = 1
    type      = "ATLEAST"
  }

  asserted_controls = [
    aws_route53recoverycontrolconfig_routing_control.primary_rc.arn,
    aws_route53recoverycontrolconfig_routing_control.secondary_rc.arn
  ]
}

# -----------------------------------------------------------------------------
# ROUTE 53 DNS FAILOVER RECORDS (CNAMEs to API Gateways)
# -----------------------------------------------------------------------------

# Primary Record
resource "aws_route53_record" "primary_api" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.api_subdomain
  type    = "CNAME"
  ttl     = 60
  records = [local.primary_fqdn]

  failover_routing_policy {
    type = "PRIMARY"
  }

  set_identifier  = "Primary-API"
  health_check_id = aws_route53_health_check.primary_health.id
}

# Secondary Record
resource "aws_route53_record" "secondary_api" {
  zone_id = data.aws_route53_zone.main.zone_id
  name    = var.api_subdomain
  type    = "CNAME"
  ttl     = 60
  records = [local.secondary_fqdn]

  failover_routing_policy {
    type = "SECONDARY"
  }

  set_identifier  = "Secondary-DR-API"
  health_check_id = aws_route53_health_check.secondary_health.id
}