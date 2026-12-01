
output "api_id" {
  description = "API Gateway REST API ID"
  value       = aws_api_gateway_rest_api.ecommerce.id
}

output "api_endpoint" {
  description = "API Gateway base URL"
  value       = aws_api_gateway_stage.dev.invoke_url
}

output "api_execution_arn" {
  description = "API Gateway execution ARN"
  value       = aws_api_gateway_rest_api.ecommerce.execution_arn
}
