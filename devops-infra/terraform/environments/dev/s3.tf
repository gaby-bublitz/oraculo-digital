resource "aws_s3_bucket" "knowledge" {
  bucket        = "oraculo-grupo02-knowledge-79b02823"
  force_destroy = false

  tags = merge(local.tags, {
    Name    = "oraculo-digital-dev-knowledge"
    Purpose = "KnowledgeStorage"
  })
}

resource "aws_s3_bucket_public_access_block" "knowledge" {
  bucket = aws_s3_bucket.knowledge.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "knowledge" {
  bucket = aws_s3_bucket.knowledge.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "knowledge" {
  bucket = aws_s3_bucket.knowledge.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "knowledge" {
  bucket = aws_s3_bucket.knowledge.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

output "knowledge_bucket_name" {
  value = aws_s3_bucket.knowledge.id
}

output "knowledge_bucket_arn" {
  value = aws_s3_bucket.knowledge.arn
}
