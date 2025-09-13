variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Bucket name prefix (must match IAM policy prefix)"
  type        = string
  default     = "project-terraform"  # change only if your IAM policy uses a different prefix
}
