# =============================================================================
# WEEK 1 - PROJECT 1: S3 Static Website with Terraform
# =============================================================================
# What this deploys:
#   1. S3 bucket configured as a static website
#   2. Bucket versioning (track changes to your files)
#   3. Lifecycle rules (auto-manage old file versions)
#   4. Bucket policy (allow public read access for website)
#   5. Upload index.html and error.html
#   6. Billing alarm (safety net for Free Tier)
#
# Commands:
#   terraform init      — download providers
#   terraform plan      — preview changes
#   terraform apply     — deploy everything
#   terraform destroy   — tear down everything (ALWAYS do this after learning!)
# =============================================================================

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

# We need a separate us-east-1 provider for billing alarms (CloudWatch billing
# metrics only exist in us-east-1 — this is an AWS quirk you should know!)
provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

# =============================================================================
# 1. S3 BUCKET — The core resource
# =============================================================================
# This is your S3 bucket. In AWS, bucket names must be GLOBALLY unique across
# all AWS accounts worldwide. That's why we use a specific name.
# =============================================================================

resource "aws_s3_bucket" "my_bucket" {
  bucket = var.bucket_name

  tags = {
    Name        = "Static Website Bucket"
    Environment = var.environment
    Project     = "Week1-S3-Website"
    ManagedBy   = "Terraform"
  }
}

# =============================================================================
# 2. BUCKET OWNERSHIP CONTROLS
# =============================================================================
# Required for making the bucket work with public access policies.
# "BucketOwnerPreferred" means the bucket owner owns all objects.
# =============================================================================

resource "aws_s3_bucket_ownership_controls" "ownership" {
  bucket = aws_s3_bucket.my_bucket.id

  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# =============================================================================
# 3. PUBLIC ACCESS BLOCK — Allow public access for website hosting
# =============================================================================
# By default, AWS blocks ALL public access to S3 (a security best practice).
# For a static website, we need to ALLOW public read access.
# In production, you'd use CloudFront instead (Week 4).
# =============================================================================

resource "aws_s3_bucket_public_access_block" "public_access" {
  bucket = aws_s3_bucket.my_bucket.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}

# =============================================================================
# 4. VERSIONING — Track every change to your files
# =============================================================================
# When versioning is enabled, S3 keeps ALL versions of an object.
# If you upload index.html 5 times, all 5 versions are stored.
# This is great for backups but costs more storage over time.
# That's why we add lifecycle rules (see below) to clean up old versions.
# =============================================================================

resource "aws_s3_bucket_versioning" "versioning" {
  bucket = aws_s3_bucket.my_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

# =============================================================================
# 5. LIFECYCLE RULES — Automatically manage old file versions
# =============================================================================
# These rules automate storage cost management:
#   Rule 1: After 30 days, move old versions to cheaper storage (Glacier)
#   Rule 2: After 90 days, permanently delete old versions
#
# Storage classes (cheapest to most expensive):
#   Glacier Instant Retrieval < Glacier < Standard
# =============================================================================

resource "aws_s3_bucket_lifecycle_configuration" "lifecycle" {
  bucket = aws_s3_bucket.my_bucket.id

  # Must depend on versioning being enabled first
  depends_on = [aws_s3_bucket_versioning.versioning]

  rule {
    id     = "move-old-versions-to-glacier"
    status = "Enabled"

    # An empty filter means this rule applies to ALL objects in the bucket
    filter {}

    # This only applies to NON-CURRENT versions (previous versions of a file)
    noncurrent_version_transition {
      noncurrent_days = 30
      storage_class   = "GLACIER"
    }

    # After 90 days, delete old versions entirely
    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }

  rule {
    id     = "abort-incomplete-uploads"
    status = "Enabled"

    filter {}

    # Clean up failed multipart uploads after 7 days
    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# =============================================================================
# 6. STATIC WEBSITE HOSTING — Turn the bucket into a web server
# =============================================================================
# This tells S3 to serve files like a web server:
#   - Requesting "/" serves index.html
#   - Any 404 error shows error.html
# =============================================================================

resource "aws_s3_bucket_website_configuration" "website" {
  bucket = aws_s3_bucket.my_bucket.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

# =============================================================================
# 7. BUCKET POLICY — Allow the world to READ your website files
# =============================================================================
# IAM policies use JSON to define permissions. This policy says:
#   - Effect: "Allow"  — permit the action
#   - Principal: "*"    — anyone (the whole internet)
#   - Action: "s3:GetObject" — only reading, not writing/deleting
#   - Resource: every object in the bucket (arn:.../*) 
#
# The jsonencode() function converts a Terraform map to JSON.
# =============================================================================

resource "aws_s3_bucket_policy" "website_policy" {
  bucket = aws_s3_bucket.my_bucket.id

  # Must wait for public access block to be configured first
  depends_on = [aws_s3_bucket_public_access_block.public_access]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid       = "PublicReadGetObject"
        Effect    = "Allow"
        Principal = "*"
        Action    = "s3:GetObject"
        Resource  = "${aws_s3_bucket.my_bucket.arn}/*"
      }
    ]
  })
}

# =============================================================================
# 8. UPLOAD WEBSITE FILES — Deploy index.html and error.html
# =============================================================================
# aws_s3_object uploads files to S3. Key points:
#   - "key" is the filename IN the bucket (like a file path)
#   - "source" is the local file to upload
#   - "content_type" tells browsers how to render the file
#   - "etag" uses filemd5() so Terraform re-uploads when the file changes
# =============================================================================

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.my_bucket.id
  key          = "index.html"
  source       = "${path.module}/website/index.html"
  content_type = "text/html"
  etag         = filemd5("${path.module}/website/index.html")
}

resource "aws_s3_object" "error" {
  bucket       = aws_s3_bucket.my_bucket.id
  key          = "error.html"
  source       = "${path.module}/website/error.html"
  content_type = "text/html"
  etag         = filemd5("${path.module}/website/error.html")
}

# =============================================================================
# 9. BILLING ALARM — Your Free Tier safety net
# =============================================================================
# This is the MOST IMPORTANT resource for beginners. It emails you when your
# AWS bill exceeds $5, so you don't get surprise charges.
#
# How it works:
#   SNS Topic → receives alarm notifications
#   SNS Subscription → sends those notifications to your email
#   CloudWatch Alarm → monitors your estimated charges
#
# NOTE: After deployment, check your email and CONFIRM the SNS subscription!
# =============================================================================

# SNS Topic — a "channel" that CloudWatch posts alerts to
resource "aws_sns_topic" "billing_alarm" {
  provider = aws.us_east_1
  name     = "billing-alarm-topic"
}

# SNS Subscription — forwards alerts from the topic to your email
resource "aws_sns_topic_subscription" "billing_email" {
  provider  = aws.us_east_1
  topic_arn = aws_sns_topic.billing_alarm.arn
  protocol  = "email"
  endpoint  = var.billing_alarm_email
}

# CloudWatch Alarm — triggers when estimated charges exceed threshold
resource "aws_cloudwatch_metric_alarm" "billing_alarm" {
  provider = aws.us_east_1

  alarm_name          = "billing-alarm-${var.billing_alarm_threshold}-usd"
  alarm_description   = "Alarm when AWS charges exceed $${var.billing_alarm_threshold}"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "EstimatedCharges"
  namespace           = "AWS/Billing"
  period              = 21600 # 6 hours (billing metrics update every ~6 hours)
  statistic           = "Maximum"
  threshold           = var.billing_alarm_threshold
  treat_missing_data  = "notBreaching"

  dimensions = {
    Currency = "USD"
  }

  alarm_actions = [aws_sns_topic.billing_alarm.arn]

  tags = {
    Name      = "Billing Alarm"
    ManagedBy = "Terraform"
  }
}
