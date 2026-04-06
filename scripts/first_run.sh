#!/bin/bash
set -e

echo "Starting LocalStack..."
docker-compose up -d localstack
sleep 5  # wait for LocalStack to be ready

# Build Lambda ZIPs
echo "Building Lambda packages..."
cd lambda
./build_lambdas.sh
cd ..

# Initialise Terraform
echo "Initialising Terraform..."
terraform init

# Plan Terraform
echo "Running Terraform plan..."
terraform plan -var-file=environments/local.tfvars

# Apply Terraform
echo "Applying Terraform..."
terraform apply -var-file=environments/local.tfvars -auto-approve

echo "Terraform outputs:"
terraform output

# Optional: test API Gateway endpoint if available
API_URL=$(terraform output -raw api_gateway_url 2>/dev/null || echo "")
if [[ -n "$API_URL" ]]; then
    echo "API Gateway URL: $API_URL"
    echo "Testing POST /payments..."
    TEST_PAYLOAD='{"amount": 123.45, "currency": "USD"}'
    HTTP_RESPONSE=$(curl -s -w "HTTPSTATUS:%{http_code}" -X POST "$API_URL/payments" \
        -H "Content-Type: application/json" \
        -d "$TEST_PAYLOAD")
    HTTP_BODY=$(echo "$HTTP_RESPONSE" | sed -e 's/HTTPSTATUS\:.*//g')
    HTTP_STATUS=$(echo "$HTTP_RESPONSE" | tr -d '\n' | sed -e 's/.*HTTPSTATUS://')
    echo "HTTP Status: $HTTP_STATUS"
    echo "Response Body: $HTTP_BODY"
    if [ "$HTTP_STATUS" -eq 200 ]; then
        echo "SUCCESS: Ingest Lambda POST /payments succeeded"
    else
        echo "ERROR: Ingest Lambda POST /payments failed"
    fi
else
    echo "NOT_FOUND: API Gateway URL not found (LocalStack may not expose it). Skipping test POST request."
fi

echo "You can view Worker Lambda and alert logs with:"
echo "docker logs -f localstack"
echo "or inspect SQS messages, DynamoDB tables, and SNS topics in LocalStack console."

echo "SUCCESS: First-run complete!"