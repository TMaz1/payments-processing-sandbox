terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.87.0"
    }
  }
}

provider "aws" {
  region = var.region

  # Sandbox mode toggle
  access_key                  = var.use_localstack ? "test" : null
  secret_key                  = var.use_localstack ? "test" : null
  s3_force_path_style         = var.use_localstack
  skip_credentials_validation = var.use_localstack
  skip_metadata_api_check     = var.use_localstack
  skip_requesting_account_id  = var.use_localstack

  endpoints {
    sqs      = var.use_localstack ? "http://localhost:4566" : null
    lambda   = var.use_localstack ? "http://localhost:4566" : null
    dynamodb = var.use_localstack ? "http://localhost:4566" : null
    s3       = var.use_localstack ? "http://localhost:4566" : null
    apigatewayv2 = var.use_localstack ? "http://localhost:4566" : null
  }
}

# Pass necessary variables to the resources module
module "resources" {
  source = "./resources"

  environment              = var.environment
  use_localstack           = var.use_localstack
  region                   = var.region
}