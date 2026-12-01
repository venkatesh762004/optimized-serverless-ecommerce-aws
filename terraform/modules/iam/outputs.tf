
output "lambda_role_arn" {
  description = "Lambda execution role ARN"
  value       = aws_iam_role.lambda_execution.arn
}

output "lambda_role_name" {
  description = "Lambda execution role name"
  value       = aws_iam_role.lambda_execution.name
}

output "order_processor_role_arn" {
  description = "IAM role ARN for the SQS order processor Lambda"
  value       = aws_iam_role.order_processor.arn
}

output "orders_api_role_arn" {
  description = "Dedicated IAM role ARN for the Orders API Lambda"
  value       = aws_iam_role.orders_api.arn
}
