resource "aws_cloudwatch_metric_alarm" "worker_errors" {
  alarm_name          = "${var.environment}-worker-lambda-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 60
  statistic           = "Sum"
  threshold           = 1

  dimensions = {
    FunctionName = aws_lambda_function.worker.function_name
  }

  alarm_description = "Alert when worker lambda has errors"
  alarm_actions = [aws_sns_topic.alerts.arn]

  tags = {
    Environment = var.environment
    Service     = "payments"
  }
}

resource "aws_cloudwatch_metric_alarm" "dlq_messages" {
  alarm_name          = "${var.environment}-payments-dlq-alert"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "ApproximateNumberOfMessagesVisible"
  namespace           = "AWS/SQS"
  period              = 60
  statistic           = "Sum"
  threshold           = 1

  dimensions = {
    QueueName = aws_sqs_queue.payments_dlq.name
  }

  alarm_description = "Alert when DLQ has messages (failed payments)"
  alarm_actions = [aws_sns_topic.alerts.arn]

  tags = {
    Environment = var.environment
    Service     = "payments"
  }
}