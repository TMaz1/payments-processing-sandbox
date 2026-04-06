resource "aws_apigatewayv2_api" "payments_api" {
  name          = "payments-api"
  protocol_type = "HTTP"
}

resource "aws_apigatewayv2_integration" "ingest_lambda_integration" {
  api_id           = aws_apigatewayv2_api.payments_api.id
  integration_type = "AWS_PROXY"
  integration_uri  = aws_lambda_function.ingest.arn
  payload_format_version = "2.0"
}

resource "aws_apigatewayv2_route" "payments_route" {
  api_id    = aws_apigatewayv2_api.payments_api.id
  route_key = "POST /payments"
  target    = "integrations/${aws_apigatewayv2_integration.ingest_lambda_integration.id}"
}

resource "aws_apigatewayv2_stage" "default" {
  api_id      = aws_apigatewayv2_api.payments_api.id
  name        = "default"
  auto_deploy = true
}

resource "aws_lambda_permission" "allow_api_gateway" {
  statement_id  = "AllowAPIGatewayInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.ingest.function_name
  principal     = "apigateway.amazonaws.com"
}