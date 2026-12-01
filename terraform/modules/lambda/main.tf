
data "archive_file" "products" {
  type        = "zip"
  source_file = "${path.root}/../backend/products/handler.py"
  output_path = "${path.module}/products.zip"
}

data "archive_file" "users" {
  type        = "zip"
  source_file = "${path.root}/../backend/users/handler.py"
  output_path = "${path.module}/users.zip"
}

data "archive_file" "cart" {
  type        = "zip"
  source_file = "${path.root}/../backend/cart/handler.py"
  output_path = "${path.module}/cart.zip"
}

data "archive_file" "orders" {
  type        = "zip"
  source_file = "${path.root}/../backend/orders/handler.py"
  output_path = "${path.module}/orders.zip"
}

data "archive_file" "order_processor" {
  type        = "zip"
  source_file = "${path.root}/../backend/orders/processor.py"
  output_path = "${path.module}/order_processor.zip"
}

resource "aws_lambda_function" "products" {
  function_name    = "${var.project_name}-${var.environment}-products"
  role             = var.lambda_role_arn
  handler          = "handler.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.products.output_path
  source_code_hash = data.archive_file.products.output_base64sha256

  environment {
    variables = {
      PRODUCTS_TABLE = "${var.project_name}-${var.environment}-products"
    }
  }

  tags = var.common_tags
}

resource "aws_lambda_function" "users" {
  function_name    = "${var.project_name}-${var.environment}-users"
  role             = var.lambda_role_arn
  handler          = "handler.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.users.output_path
  source_code_hash = data.archive_file.users.output_base64sha256

  environment {
    variables = {
      USERS_TABLE = "${var.project_name}-${var.environment}-users"
    }
  }

  tags = var.common_tags
}

resource "aws_lambda_function" "cart" {
  function_name    = "${var.project_name}-${var.environment}-cart"
  role             = var.lambda_role_arn
  handler          = "handler.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.cart.output_path
  source_code_hash = data.archive_file.cart.output_base64sha256

  environment {
    variables = {
      CART_TABLE     = "${var.project_name}-${var.environment}-cart"
      PRODUCTS_TABLE = "${var.project_name}-${var.environment}-products"
    }
  }

  tags = var.common_tags
}

resource "aws_lambda_function" "orders" {
  function_name    = "${var.project_name}-${var.environment}-orders"
  role             = var.orders_api_role_arn
  handler          = "handler.lambda_handler"
  runtime          = "python3.12"
  filename         = data.archive_file.orders.output_path
  source_code_hash = data.archive_file.orders.output_base64sha256

  environment {
  variables = {
    ORDERS_TABLE     = "${var.project_name}-${var.environment}-orders"
    ORDERS_QUEUE_URL = var.orders_queue_url
    PRODUCTS_TABLE   = "${var.project_name}-${var.environment}-products"
    CART_TABLE       = "${var.project_name}-${var.environment}-cart"
  }
}

  tags = var.common_tags
}


resource "aws_lambda_function" "order_processor" {
  function_name    = "${var.project_name}-${var.environment}-order-processor"
  role             = var.order_processor_role_arn
  runtime          = "python3.12"
  handler          = "processor.lambda_handler"
  filename         = data.archive_file.order_processor.output_path
  source_code_hash = data.archive_file.order_processor.output_base64sha256
  timeout          = 30
  memory_size      = 128

  environment {
    variables = {
      ORDERS_TABLE = "${var.project_name}-${var.environment}-orders"
    }
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-order-processor"
  })
}

resource "aws_lambda_event_source_mapping" "orders" {
  event_source_arn        = var.orders_queue_arn
  function_name           = aws_lambda_function.order_processor.arn
  batch_size              = 10
  enabled                 = true
  function_response_types = ["ReportBatchItemFailures"]
}
