# Payments Processing Terraform Sandbox

## Overview

This repository demonstrates a **production-inspired serverless payment processing architecture** deployed in a **sandboxed AWS LocalStack environment**.

It simulates **handling customer payments safely**, following best practices in **security, IAM, and observability**, and is designed for **developers to experiment, learn, and showcase infrastructure-as-code skills** without touching real AWS accounts.

---

## Quick Start (Docker-First)

```bash
git clone https://github.com/TMaz1/payments-processing-sandbox.git
cd payments-processing-sandbox
docker-compose build
docker-compose up -d
docker-compose exec terraform bash -c "./scripts/first_run.sh"
```

Then test the API:

```bash
curl -X POST "$API_GATEWAY_URL/payments" \
  -H "Content-Type: application/json" \
  -d '{"amount": 123.45, "currency": "GBP"}'
```

> All AWS services (Lambda, SQS, DynamoDB, S3, API Gateway, CloudWatch) are sandboxed inside LocalStack — no real AWS credentials are required.

---

## Table of Contents

1. [Architecture](#architecture)
2. [Project Structure](#project-structure)
3. [Diagram](#diagram)
4. [Data Model](#data-model-simplified)
5. [AWS Services Used](#aws-services-used)
6. [Sandbox Setup (LocalStack + Terraform Docker)](#sandbox-setup-localstack--terraform-docker)
7. [Testing Endpoints (Sandboxed)](#testing-endpoints-sandboxed)
8. [Simulating Failures](#simulating-failures)
9. [Observability](#observability)
10. [Security & Compliance](#security--compliance)
11. [Design Decisions (Payments-Focused)](#design-decisions-payments-focused)
12. [Cleanup](#cleanup)
13. [Production Readiness & Future Improvements](#production-readiness--future-improvements)

---

## Architecture

### Flow: Payment Processing

1. **Customer makes a payment** (e.g., £50).
2. **Frontend** calls **API Gateway** → triggers **Ingest Lambda**.
3. **Ingest Lambda**:

   * Parses request
   * Writes to `payments_pending` DynamoDB table
   * Pushes message to SQS queue
4. **Worker Lambda** picks up SQS message:

   * Calls external payment API (mocked)
   * On success → writes `payments_processed`
   * On failure → pushes to DLQ
   * Saves receipts to S3 (mocked)
5. **Monitoring & Alerts**:

   * CloudWatch alarms for Lambda errors and DLQ messages
   * Optional mock alert Lambda (SNS/Slack/SMS)

---

## Project Structure

```
├─ lambda/              # Lambda source code and build scripts
├─ terraform/           # Terraform configuration
├─ scripts/             # Automation scripts (e.g. first_run.sh)
├─ environments/        # tfvars for different environments
└─ docker-compose.yml   # LocalStack + Terraform services
```

---

### Diagram

![Architecture Diagram](./docs/architecture.png)

---

## Data Model (Simplified)

### payments_pending

* id (PK)
* idempotencyKey
* amount
* currency
* status
* createdAt

### payments_processed

* id (PK)
* amount
* currency
* status
* processedAt

---

## AWS Services Used

| Service     | Purpose                                                 |
| ----------- | ------------------------------------------------------- |
| Lambda      | Serverless processing for ingest and worker logic       |
| SQS         | Queue to decouple ingestion and processing              |
| DynamoDB    | Persist payments in `pending` and `processed` tables    |
| S3          | Store receipts securely (sandboxed)                     |
| API Gateway | Expose ingest endpoint to frontend                      |
| CloudWatch  | Monitor errors, DLQ messages, and trigger alerts        |
| IAM         | Enforce least-privilege roles for Lambdas and Terraform |

---

## Sandbox Setup (LocalStack + Terraform Docker)

Run everything in Docker — no real AWS credentials are needed.

### 1. Clone the repo

```bash
git clone https://github.com/TMaz1/payments-processing-sandbox.git
cd payments-processing-sandbox
```

### 2. Build and start Docker containers

```bash
docker-compose build
docker-compose up -d
```

* `localstack` runs all mocked AWS services
* `terraform` includes Terraform CLI + Lambda build dependencies

### 3. Build Lambdas and deploy infrastructure

```bash
docker-compose exec terraform bash -c "./scripts/first_run.sh"
```

This script will:

* Build Lambda ZIPs (`ingest`, `worker`, `alert_logger`)
* Initialise Terraform
* Apply infrastructure using `environments/local.tfvars`
* Output resource URLs and IDs

### 4. Inspect logs (optional)

```bash
docker logs -f localstack
```

> Watch Lambda invocations, SQS processing, and S3 uploads in real-time — all sandboxed.

---

## Testing Endpoints (Sandboxed)

```bash
curl -X POST "$API_GATEWAY_URL/payments" \
     -H "Content-Type: application/json" \
     -d '{"amount": 123.45, "currency": "USD"}'
```

* Worker Lambda processes messages asynchronously → check logs for results

### Example Responses

#### Success

```json
{
  "message": "Payment accepted",
  "id": "auto-1712345678901"
}
```

#### Duplicate / Idempotent Retry

```json
{
  "message": "Duplicate ignored (idempotent)",
  "id": "auto-1712345678901"
}
```

---

### Simulating Failures

The Worker Lambda randomly fails (~20%) to simulate real-world provider instability:

* Observe SQS retry behavior
* Messages eventually go to DLQ
* Error logs in LocalStack

```bash
docker logs -f localstack
```

---

## Observability

CloudWatch alarms in LocalStack monitor:

* Lambda errors
* DLQ message count

Logs can be inspected via:

```bash
docker logs -f localstack
```

> In production, these alarms should trigger SNS/email notifications.

---

## Security & Compliance

* **No AWS credentials in code** — sandbox uses LocalStack
* **Least-privilege IAM roles**:

  * Ingest Lambda → write-only to `payments_pending` + SQS
  * Worker Lambda → read/write to DynamoDB, write-only to S3, DLQ access
* **Encrypted storage**: DynamoDB and S3
* **Idempotency keys** prevent double-charging
* Monitoring & alerts are sandboxed

---

## Design Decisions (Payments-Focused)

* **SQS decoupling** → handle unpredictable traffic spikes
* **Lambda separation** → ingest responds fast, worker handles processing
* **At-least-once processing + idempotency** → avoid double-charges
* **Dead-letter queue (DLQ)** → audit trail for failed payments
* **DynamoDB state separation** → `pending` vs `processed`
* **Durability over immediacy** → prioritize correctness over speed
* **Observability as first-class** → monitor failures in real-time

---

## Cleanup

```bash
cd terraform

# or just `terraform destroy` is local.tfvars is empty
terraform destroy -var-file=environments/local.tfvars

docker-compose down
```

---

## Production Readiness & Future Improvements

To deploy in **real AWS**, toggle:

```hcl
use_localstack = false   # production
use_localstack = true    # sandbox (default)
```

Changes needed for production:

* Replace mocked AWS clients with real SDK integrations
* Configure IAM roles with real permissions
* Add structured error handling and retry strategies with exponential backoff
* Integrate a real payment provider (e.g. Stripe)
* Securely store secrets (Secrets Manager / Parameter Store)
* Enable real CloudWatch metrics, alarms, and alerting (SNS)
* Implement request validation and distributed tracing (e.g., X-Ray)
* Introduce infrastructure separation for dev/staging/prod
* Add CI/CD for Terraform and Lambda deployments

> Sandbox is fully functional for learning, testing, and prototyping — production requires these additional safety and observability measures.