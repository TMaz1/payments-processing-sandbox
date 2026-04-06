# Dead Letter Queue
resource "aws_sqs_queue" "payments_dlq" {
  name = var.payments_dlq_name
}

# Payments Queue
resource "aws_sqs_queue" "payments_queue" {
  name                       = var.payments_queue_name
  visibility_timeout_seconds  = 30
  redrive_policy             = jsonencode({
    deadLetterTargetArn = aws_sqs_queue.payments_dlq.arn
    maxReceiveCount     = 3
  })

#   encryption {
#     enabled = true
#     kms_master_key_id = "alias/aws/sqs"  # Use the AWS managed key for SQS encryption
#   }
}