# =============================================================================
# VARIABLES - Week 1 Project 1: S3 Static Website
# =============================================================================
# Variables let you parameterize your Terraform config so you don't hardcode
# values. You can override these in terraform.tfvars or via CLI flags.
# =============================================================================

variable "aws_region" {
  description = "AWS region to deploy resources in"
  type        = string
  default     = "ap-south-1"
}

variable "bucket_name" {
  description = "Globally unique name for the S3 bucket"
  type        = string
  default     = "anish-terraform-demo-bucket-12345"
}

variable "environment" {
  description = "Environment tag (Dev, Staging, Prod)"
  type        = string
  default     = "Dev"
}

# ---------------------------------------------------------------------------
# Billing Alarm
# ---------------------------------------------------------------------------
variable "billing_alarm_threshold" {
  description = "Monthly billing threshold in USD to trigger alarm"
  type        = number
  default     = 5
}

variable "billing_alarm_email" {
  description = "Email address to receive billing alarm notifications"
  type        = string
  # No default — you MUST provide this in terraform.tfvars
}
