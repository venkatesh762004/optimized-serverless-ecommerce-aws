
variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
}

variable "common_tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}

variable "products_lambda_arn" {
  type = string
}

variable "users_lambda_arn" {
  type = string
}

variable "cart_lambda_arn" {
  type = string
}

variable "orders_lambda_arn" {
  type = string
}

variable "user_pool_arn" {
  description = "Cognito User Pool ARN for API authentication"
  type        = string
}
