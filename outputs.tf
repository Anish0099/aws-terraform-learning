# =============================================================================
# OUTPUTS - Values displayed after terraform apply
# =============================================================================
# Outputs are useful for:
#   1. Seeing important info (like your website URL) after deployment
#   2. Passing values between Terraform modules (you'll learn this in Week 3)
# =============================================================================

output "website_url" {
  description = "URL of the S3 static website"
  value       = "http://${aws_s3_bucket_website_configuration.website.website_endpoint}"
}

output "bucket_name" {
  description = "Name of the S3 bucket"
  value       = aws_s3_bucket.my_bucket.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket (used in policies)"
  value       = aws_s3_bucket.my_bucket.arn
}

output "bucket_region" {
  description = "AWS region of the bucket"
  value       = aws_s3_bucket.my_bucket.region
}
