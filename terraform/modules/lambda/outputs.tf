
output "products_lambda_arn" {
  description = "Products Lambda function ARN"
  value       = aws_lambda_function.products.arn
}

output "users_lambda_arn" {
  description = "Users Lambda function ARN"
  value       = aws_lambda_function.users.arn
}

output "cart_lambda_arn" {
  description = "Cart Lambda function ARN"
  value       = aws_lambda_function.cart.arn
}

output "orders_lambda_arn" {
  description = "Orders Lambda function ARN"
  value       = aws_lambda_function.orders.arn
}
