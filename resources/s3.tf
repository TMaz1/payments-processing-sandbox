resource "aws_s3_bucket" "receipts" {
  bucket = var.receipts_bucket

  server_side_encryption_configuration {
    rule {
      apply_server_side_encryption_by_default {
        sse_algorithm = "AES256"
      }
    }
  }

  force_destroy = var.use_localstack ? true : false
  acl           = "private"
}