resource "aws_cloudwatch_log_group" "ingest_logs" {
  name              = "/aws/lambda/${var.lambda_ingest_name}"
  retention_in_days = 14
}

resource "aws_cloudwatch_log_group" "worker_logs" {
  name              = "/aws/lambda/${var.lambda_worker_name}"
  retention_in_days = 14
}