output "bucket_name" {
  description = "S3 bucket name"
  value       = aws_s3_bucket.site.bucket
}

output "website_url" {
  description = "Public website endpoint"
  value       = "http://${aws_s3_bucket_website_configuration.site.website_endpoint}"
}
