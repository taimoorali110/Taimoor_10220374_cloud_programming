terraform {
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
    random = { source = "hashicorp/random", version = "~> 3.0" }
  }
}

provider "aws" {
  region = var.region
}

# Unique bucket name: <prefix>-<randomhex>
resource "random_id" "suffix" { byte_length = 4 }
locals { bucket_name = "${var.project_name}-${random_id.suffix.hex}" }

# 1) Bucket
resource "aws_s3_bucket" "site" {
  bucket = local.bucket_name
}

# 2) Object ownership = bucket owner (no ACLs)
resource "aws_s3_bucket_ownership_controls" "site" {
  bucket = aws_s3_bucket.site.id
  rule { object_ownership = "BucketOwnerEnforced" }
}

# 3) Public access settings: allow bucket policy, keep ACLs blocked
resource "aws_s3_bucket_public_access_block" "site" {
  bucket                  = aws_s3_bucket.site.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

# 4) Enable static website hosting
resource "aws_s3_bucket_website_configuration" "site" {
  bucket = aws_s3_bucket.site.id
  index_document { suffix = "index.html" }
  error_document { key = "index.html" }
}

# 5) Public-read bucket policy (GET only)
resource "aws_s3_bucket_policy" "public_read" {
  bucket = aws_s3_bucket.site.id
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{
      Sid: "PublicReadGetObject",
      Effect: "Allow",
      Principal: "*",
      Action: ["s3:GetObject"],
      Resource: "arn:aws:s3:::${aws_s3_bucket.site.id}/*"
    }]
  })
  depends_on = [aws_s3_bucket_public_access_block.site]
}

# 6) Upload your page
resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.site.id
  key          = "index.html"
  source       = "${path.module}/index.html"
  content_type = "text/html"
  etag         = filemd5("${path.module}/index.html")
}
