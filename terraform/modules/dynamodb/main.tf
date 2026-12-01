
resource "aws_dynamodb_table" "products" {
  name         = "${var.project_name}-${var.environment}-products"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "product_id"

  attribute {
    name = "product_id"
    type = "S"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-products"
  })
}

resource "aws_dynamodb_table" "users" {
  name         = "${var.project_name}-${var.environment}-users"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "user_id"

  attribute {
    name = "user_id"
    type = "S"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-users"
  })
}

resource "aws_dynamodb_table" "cart" {
  name         = "${var.project_name}-${var.environment}-cart"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "user_id"
  range_key    = "product_id"

  attribute {
    name = "user_id"
    type = "S"
  }

  attribute {
    name = "product_id"
    type = "S"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-cart"
  })
}

resource "aws_dynamodb_table" "orders" {
  name         = "${var.project_name}-${var.environment}-orders"
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "order_id"

  attribute {
    name = "order_id"
    type = "S"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-orders"
  })
}
