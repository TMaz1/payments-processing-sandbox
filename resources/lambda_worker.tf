resource "aws_lambda_function" "worker" {
  function_name = var.lambda_worker_name
  role          = aws_iam_role.worker_lambda_role.arn
  handler       = var.lambda_handler
  runtime       = var.lambda_runtime
  filename      = "${path.module}/../lambda/worker.zip"
  memory_size   = var.lambda_memory
  timeout       = var.lambda_timeout

  environment {
    variables = {
      PAYMENTS_PENDING_TABLE  = aws_dynamodb_table.payments_pending.name
      PAYMENTS_PROCESSED_TABLE = aws_dynamodb_table.payments_processed.name
      RECEIPTS_BUCKET        = aws_s3_bucket.receipts.bucket
    }
  }
}

resource "aws_lambda_event_source_mapping" "sqs_to_worker" {
  event_source_arn = aws_sqs_queue.payments_queue.arn
  function_name    = aws_lambda_function.worker.arn
  batch_size       = var.sqs_batch_size
}