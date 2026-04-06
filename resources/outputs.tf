output "payments_queue_url" {
  value = aws_sqs_queue.payments_queue.id
}

output "payments_dlq_url" {
  value = aws_sqs_queue.payments_dlq.id
}

output "payments_pending_table_name" {
  value = aws_dynamodb_table.payments_pending.name
}

output "payments_processed_table_name" {
  value = aws_dynamodb_table.payments_processed.name
}

output "receipts_bucket_name" {
  value = aws_s3_bucket.receipts.bucket
}

output "api_gateway_url" {
  value = aws_apigatewayv2_stage.default.invoke_url
}