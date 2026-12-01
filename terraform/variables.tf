variable "project_name" {
  description = "Name of the serverless e-commerce project"
  type        = string
  default     = "serverless-ecommerce"
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-west-2"
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "dev"
}