
variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
}

variable "common_tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}

variable "lambda_role_arn" {
  description = "IAM execution role ARN for Lambda"
  type        = string
}

variable "orders_queue_url" {
  description = "SQS orders queue URL"
  type        = string
}

variable "orders_queue_arn" {
  description = "ARN of the SQS orders queue"
  type        = string
}

variable "order_processor_role_arn" {
  description = "Dedicated IAM role ARN for the order processor Lambda"
  type        = string
}

variable "orders_api_role_arn" {
  description = "Dedicated IAM role ARN for the Orders API Lambda"
  type        = string
}
