# general
variable "environment" {
  type        = string
  default     = "dev"
  description = "Environment (dev/prod)"
}

variable "region" {
  type        = string
  default     = "us-east-1"
  description = "AWS region to deploy to"
}

variable "use_localstack" {
  type        = bool
  default     = true
  description = "Toggle for sandbox (true) vs production (false)"
}


# lambda
variable "lambda_ingest_name" {
  type        = string
  default     = "ingest-lambda"
}

variable "lambda_worker_name" {
  type        = string
  default     = "worker-lambda"
}

variable "lambda_runtime" {
  type    = string
  default = "nodejs18.x"
}

variable "lambda_handler" {
  type    = string
  default = "index.handler"
}

variable "lambda_memory" {
  type    = number
  default = 128
}

variable "lambda_timeout" {
  type    = number
  default = 10
}


# s3
variable "receipts_bucket" {
  type    = string
  default = "payment-receipts-bucket"
}


# sqs
variable "payments_queue_name" {
  type    = string
  default = "payments-queue"
}

variable "payments_dlq_name" {
  type    = string
  default = "payments-dlq"
}

variable "sqs_batch_size" {
  type    = number
  default = 5
}


# dynamoDB
variable "payments_pending_table" {
  type    = string
  default = "payments_pending"
}

variable "payments_processed_table" {
  type    = string
  default = "payments_processed"
}