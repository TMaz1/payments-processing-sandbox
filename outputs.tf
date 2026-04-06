output "payments_queue_url" {
  value = module.resources.payments_queue_url
}

output "payments_dlq_url" {
  value = module.resources.payments_dlq_url
}

output "payments_pending_table_name" {
  value = module.resources.payments_pending_table_name
}

output "payments_processed_table_name" {
  value = module.resources.payments_processed_table_name
}

output "receipts_bucket_name" {
  value = module.resources.receipts_bucket_name
}

output "api_gateway_url" {
  value = module.resources.api_gateway_url
}