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