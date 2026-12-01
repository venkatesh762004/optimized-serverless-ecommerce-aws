
output "orders_queue_id" {
  description = "Orders SQS queue ID"
  value       = aws_sqs_queue.orders.id
}

output "orders_queue_arn" {
  description = "Orders SQS queue ARN"
  value       = aws_sqs_queue.orders.arn
}

output "orders_queue_url" {
  description = "Orders SQS queue URL"
  value       = aws_sqs_queue.orders.url
}

output "orders_dlq_arn" {
  description = "Orders dead-letter queue ARN"
  value       = aws_sqs_queue.orders_dlq.arn
}
