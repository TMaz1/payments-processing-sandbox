resource "aws_lambda_function" "ingest" {
  function_name = var.lambda_ingest_name
  role          = aws_iam_role.ingest_lambda_role.arn
  handler       = var.lambda_handler
  runtime       = var.lambda_runtime
  filename      = "${path.module}/../lambda/ingest.zip"
  memory_size   = var.lambda_memory
  timeout       = var.lambda_timeout

  environment {
    variables = {
      PAYMENTS_TABLE = aws_dynamodb_table.payments_pending.name
      QUEUE_URL      = aws_sqs_queue.payments_queue.id
    }
  }
}