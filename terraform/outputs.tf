output "project_name" {
  description = "Serverless E-Commerce project name"
  value       = local.project_name
}

output "aws_region" {
  description = "AWS deployment region"
  value       = var.aws_region
}

output "environment" {
  description = "Deployment environment"
  value       = local.environment
}