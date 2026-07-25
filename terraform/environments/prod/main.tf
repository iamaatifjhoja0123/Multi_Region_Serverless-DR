locals {
  # Ek standard prefix generate kar rahe hain resources ke naam ke liye
  prefix = "${var.project_name}-${var.environment}"
}

# -----------------------------------------------------------------------------
# 1. DATA LAYER (Global DynamoDB Table)
# -----------------------------------------------------------------------------
module "dynamodb_global" {
  source = "../../modules/dynamodb_global"

  # Dono providers paas kiye taaki replicas dono jagah ban sakein
  providers = {
    aws.primary   = aws.primary
    aws.secondary = aws.secondary
  }

  table_name       = "${local.prefix}-users-table"
  primary_region   = var.primary_region
  secondary_region = var.secondary_region
}

# -----------------------------------------------------------------------------
# 2. COMPUTE LAYER - PRIMARY (us-east-1)
# -----------------------------------------------------------------------------
module "primary_app" {
  source = "../../modules/serverless_app"

  # Sirf primary provider pass kiya
  providers = {
    aws = aws.primary
  }

  app_name   = "${local.prefix}-primary-api"
  table_name = module.dynamodb_global.table_name

  # Lambda ko DB create hone ke baad hi provision hona chahiye
  depends_on = [module.dynamodb_global]
}

# -----------------------------------------------------------------------------
# 3. COMPUTE LAYER - SECONDARY (eu-west-1)
# -----------------------------------------------------------------------------
module "secondary_app" {
  source = "../../modules/serverless_app"

  # Sirf secondary provider pass kiya
  providers = {
    aws = aws.secondary
  }

  app_name   = "${local.prefix}-secondary-api"
  table_name = module.dynamodb_global.table_name

  depends_on = [module.dynamodb_global]
}

# -----------------------------------------------------------------------------
# 4. ROUTING LAYER (Route 53 + Application Recovery Controller)
# -----------------------------------------------------------------------------
module "route53_arc" {
  source = "../../modules/route53_arc"

  # ARC globally handle hota hai, but API calls primary se bhej rahe hain
  providers = {
    aws = aws.primary
  }

  domain_name           = var.domain_name
  api_subdomain         = var.api_subdomain
  primary_api_endpoint  = module.primary_app.api_gateway_url
  secondary_api_endpoint = module.secondary_app.api_gateway_url

  # Ensures APIs are fully deployed before configuring routing
  depends_on = [module.primary_app, module.secondary_app]
}