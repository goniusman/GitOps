terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}


variable "use_floci" {
  description = "Use Floci AWS emulator locally"
  type        = bool
  default     = true
}

variable "aws_region" {
  type    = string
  default = "us-east-1"
}

locals {
  floci_endpoint = "http://localhost:4566"
}

provider "aws" {
  region = var.aws_region

  access_key = var.use_floci ? "mock_access_key" : null
  secret_key = var.use_floci ? "mock_secret_key" : null

  skip_credentials_validation = var.use_floci
  skip_metadata_api_check    = var.use_floci
  skip_requesting_account_id = var.use_floci

  s3_use_path_style = var.use_floci

  dynamic "endpoints" {
    for_each = var.use_floci ? [1] : []

    content {
      # Networking
      ec2 = local.floci_endpoint

      # Storage
      s3 = local.floci_endpoint
      rds = local.floci_endpoint

      # Identity and access
      iam = local.floci_endpoint
      sts = local.floci_endpoint

      # Containers / Kubernetes
      eks = local.floci_endpoint

      # Configuration
      ssm = local.floci_endpoint

      # Additional services
      dynamodb       = local.floci_endpoint
      lambda         = local.floci_endpoint
      sqs            = local.floci_endpoint
      sns            = local.floci_endpoint
      secretsmanager  = local.floci_endpoint
      cloudwatchlogs = local.floci_endpoint
    }
  }
}