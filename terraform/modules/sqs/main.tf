
resource "aws_sqs_queue" "orders_dlq" {
  name                      = "${var.project_name}-${var.environment}-orders-dlq"
  message_retention_seconds = 1209600

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-orders-dlq"
  })
}

resource "aws_sqs_queue" "orders" {
  name                       = "${var.project_name}-${var.environment}-orders"
  visibility_timeout_seconds = 180
  message_retention_seconds  = 345600
  receive_wait_time_seconds  = 20

  redrive_policy = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.orders_dlq.arn
    maxReceiveCount     = 3
  })

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-orders"
  })
}
