
data "aws_iam_policy_document" "lambda_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "lambda_execution" {
  name               = "${var.project_name}-${var.environment}-lambda-execution-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-lambda-execution-role"
  })
}

resource "aws_iam_role_policy_attachment" "lambda_basic_execution" {
  role       = aws_iam_role.lambda_execution.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "lambda_dynamodb" {
  name = "${var.project_name}-${var.environment}-lambda-dynamodb-policy"
  role = aws_iam_role.lambda_execution.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"

        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:Query",
          "dynamodb:Scan",
          "dynamodb:UpdateItem"
        ]

        Resource = [
          "arn:aws:dynamodb:*:*:table/${var.project_name}-${var.environment}-products",
          "arn:aws:dynamodb:*:*:table/${var.project_name}-${var.environment}-users",
          "arn:aws:dynamodb:*:*:table/${var.project_name}-${var.environment}-cart",
          "arn:aws:dynamodb:*:*:table/${var.project_name}-${var.environment}-orders"
        ]
      }
    ]
  })
}

# Dedicated Order Processor Role
resource "aws_iam_role" "order_processor" {
  name               = "${var.project_name}-${var.environment}-order-processor-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-order-processor-role"
  })
}

resource "aws_iam_role_policy_attachment" "order_processor_basic_execution" {
  role       = aws_iam_role.order_processor.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "order_processor_dynamodb" {
  name = "${var.project_name}-${var.environment}-order-processor-dynamodb-policy"
  role = aws_iam_role.order_processor.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = ["dynamodb:UpdateItem"]
        Resource = [
          "arn:aws:dynamodb:*:*:table/${var.project_name}-${var.environment}-orders"
        ]
      }
    ]
  })
}

resource "aws_iam_role_policy" "order_processor_sqs" {
  name = "${var.project_name}-${var.environment}-order-processor-sqs-policy"
  role = aws_iam_role.order_processor.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage",
          "sqs:GetQueueAttributes",
          "sqs:ChangeMessageVisibility"
        ]
        Resource = [
          "arn:aws:sqs:*:*:${var.project_name}-${var.environment}-orders"
        ]
      }
    ]
  })
}

# Dedicated Orders API Lambda Role
resource "aws_iam_role" "orders_api" {
  name               = "${var.project_name}-${var.environment}-orders-api-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume_role.json

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-orders-api-role"
  })
}

resource "aws_iam_role_policy_attachment" "orders_api_basic_execution" {
  role       = aws_iam_role.orders_api.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_iam_role_policy" "orders_api_permissions" {
  name = "${var.project_name}-${var.environment}-orders-api-policy"
  role = aws_iam_role.orders_api.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:DeleteItem"
        ]
        Resource = [
          "arn:aws:dynamodb:*:*:table/${var.project_name}-${var.environment}-orders",
           "arn:aws:dynamodb:*:*:table/${var.project_name}-${var.environment}-cart"
        ]
      },
      {
        Effect = "Allow"
        Action = ["sqs:SendMessage"]
        Resource = [
          "arn:aws:sqs:*:*:${var.project_name}-${var.environment}-orders"
        ]
      }
    ]
  })
}
