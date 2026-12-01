
locals {
  project_name = var.project_name
  environment  = var.environment

  common_tags = {
    Project     = local.project_name
    Environment = local.environment
    ManagedBy   = "Terraform"
  }
}

# S3 Frontend
module "s3" {
  source = "./modules/s3"

  project_name                = var.project_name
  environment                 = var.environment
  common_tags                 = local.common_tags
  cloudfront_distribution_arn = module.cloudfront.distribution_arn
}

# CloudFront Distribution
module "cloudfront" {
  source = "./modules/cloudfront"

  project_name                = var.project_name
  environment                 = var.environment
  bucket_id                   = module.s3.bucket_id
  bucket_regional_domain_name = module.s3.bucket_regional_domain_name
  common_tags                 = local.common_tags
}

# Allow CloudFront to access the private S3 bucket
resource "aws_s3_bucket_policy" "frontend" {
  bucket = module.s3.bucket_id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipalReadOnly"
        Effect = "Allow"

        Principal = {
          Service = "cloudfront.amazonaws.com"
        }

        Action   = "s3:GetObject"
        Resource = "${module.s3.bucket_arn}/*"

        Condition = {
          StringEquals = {
            "AWS:SourceArn" = module.cloudfront.distribution_arn
          }
        }
      }
    ]
  })
}

# DynamoDB Tables
module "dynamodb" {
  source = "./modules/dynamodb"

  project_name = var.project_name
  environment  = var.environment
  common_tags  = local.common_tags
}

# IAM Roles and Policies
module "iam" {
  source = "./modules/iam"

  project_name = var.project_name
  environment  = var.environment
  common_tags  = local.common_tags
}

# Cognito Authentication
module "cognito" {
  source = "./modules/cognito"

  project_name = var.project_name
  environment  = var.environment
  common_tags  = local.common_tags
}

# SQS Order Queue and Dead Letter Queue
module "sqs" {
  source = "./modules/sqs"

  project_name = var.project_name
  environment  = var.environment
  common_tags  = local.common_tags
}

# Lambda Functions and SQS Order Processor
module "lambda" {
  source = "./modules/lambda"

  project_name        = var.project_name
  environment         = var.environment
  common_tags         = local.common_tags
  lambda_role_arn     = module.iam.lambda_role_arn
  orders_api_role_arn = module.iam.orders_api_role_arn

  order_processor_role_arn = module.iam.order_processor_role_arn
  orders_queue_url         = module.sqs.orders_queue_url
  orders_queue_arn         = module.sqs.orders_queue_arn

  depends_on = [module.iam]
}

# API Gateway
module "api_gateway" {
  source = "./modules/api-gateway"

  project_name = var.project_name
  environment  = var.environment
  aws_region   = var.aws_region
  common_tags  = local.common_tags

  products_lambda_arn = module.lambda.products_lambda_arn
  users_lambda_arn    = module.lambda.users_lambda_arn
  cart_lambda_arn     = module.lambda.cart_lambda_arn
  orders_lambda_arn   = module.lambda.orders_lambda_arn
  user_pool_arn       = module.cognito.user_pool_arn
}
