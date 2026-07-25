terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
      configuration_aliases = [
        aws.primary,
        aws.secondary
      ]
    }
  }
}

# -----------------------------------------------------------------------------
# GLOBAL DYNAMODB TABLE WITH CROSS-REGION REPLICATION
# -----------------------------------------------------------------------------
resource "aws_dynamodb_table" "global_table" {
  provider = aws.primary

  name         = var.table_name
  billing_mode = var.billing_mode
  hash_key     = "pk"
  range_key    = "sk"

  # DynamoDB Global Tables REQUIRE Streams to be enabled
  stream_enabled   = true
  stream_view_type = "NEW_AND_OLD_IMAGES"

  # Core Primary Schema
  attribute {
    name = "pk"
    type = "S"
  }

  attribute {
    name = "sk"
    type = "S"
  }

  # Point-In-Time Recovery (RPO Protection)
  point_in_time_recovery {
    enabled = true
  }

  # Server-Side Encryption (AWS KMS Managed)
  server_side_encryption {
    enabled = true
  }

  # Cross-Region Secondary Replica Definition
  replica {
    region_name = var.secondary_region

    # PITR must be enabled on the replica side as well
    point_in_time_recovery = true
  }

  tags = {
    Name        = var.table_name
    Type        = "GlobalTable"
    Replication = "Active-Active"
  }
}