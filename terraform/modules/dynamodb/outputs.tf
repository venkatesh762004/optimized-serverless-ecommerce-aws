
output "products_table_name" {
  value = aws_dynamodb_table.products.name
}

output "users_table_name" {
  value = aws_dynamodb_table.users.name
}

output "cart_table_name" {
  value = aws_dynamodb_table.cart.name
}

output "orders_table_name" {
  value = aws_dynamodb_table.orders.name
}
