# SNS Topic
resource "aws_sns_topic" "alerts" {
  name = "${var.environment}-payment-alerts"
}

# Lambda for logging alerts
resource "aws_lambda_function" "alert_logger" {
  function_name = "${var.environment}-alert-logger"
  role          = aws_iam_role.worker_lambda_role.arn # reuse sandbox worker role
  handler       = "index.handler"
  runtime       = "nodejs18.x"
  filename      = "../lambda/alert_logger.zip"
  memory_size   = 128
  timeout       = 10
}

# Subscribe Lambda to SNS
resource "aws_sns_topic_subscription" "alert_logger_sub" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "lambda"
  endpoint  = aws_lambda_function.alert_logger.arn
}

# Allow SNS to invoke Lambda
resource "aws_lambda_permission" "allow_sns" {
  statement_id  = "AllowSNSInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.alert_logger.function_name
  principal     = "sns.amazonaws.com"
}