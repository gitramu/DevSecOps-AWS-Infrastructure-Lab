data "aws_caller_identity" "current" {}

locals {
  bucket_name = "devsecops-lab-cloudtrail-${data.aws_caller_identity.current.account_id}-use1"
  trail_name  = "devsecops-lab-management-trail"

  trail_arn = "arn:aws:cloudtrail:us-east-1:${data.aws_caller_identity.current.account_id}:trail/${local.trail_name}"

  log_group_name = "/aws/cloudtrail/devsecops-lab"
  log_group_arn  = "arn:aws:logs:us-east-1:${data.aws_caller_identity.current.account_id}:log-group:${local.log_group_name}"
}

# KMS key policy: account administration, CloudTrail encryption,
# and encryption for this specific CloudWatch log group.
#
# The wildcard resource is required in a KMS key policy.
# Account-root administration is retained for recovery and administration.
#checkov:skip=CKV_AWS_109:Account-root key administration is retained for recovery; service access is constrained by principal and encryption context.
#checkov:skip=CKV_AWS_111:KMS key policy uses the required wildcard resource scope; service permissions are constrained by conditions.
#checkov:skip=CKV_AWS_356:Wildcard resource scope is required in a KMS key policy.
data "aws_iam_policy_document" "cloudtrail_kms" {
  statement {
    sid    = "EnableAccountAdministration"
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = ["arn:aws:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    actions   = ["kms:*"]
    resources = ["*"]
  }

  statement {
    sid    = "AllowCloudTrailToEncryptLogs"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["kms:GenerateDataKey*", "kms:DescribeKey"]
    resources = ["*"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = [local.trail_arn]
    }

    condition {
      test     = "StringLike"
      variable = "kms:EncryptionContext:aws:cloudtrail:arn"
      values   = ["arn:aws:cloudtrail:*:${data.aws_caller_identity.current.account_id}:trail/*"]
    }
  }

  statement {
    sid    = "AllowCloudWatchLogsEncryption"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["logs.us-east-1.amazonaws.com"]
    }

    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:Describe*"
    ]

    resources = ["*"]

    condition {
      test     = "ArnEquals"
      variable = "kms:EncryptionContext:aws:logs:arn"
      values   = [local.log_group_arn]
    }
  }
}

resource "aws_kms_key" "cloudtrail" {
  description             = "Dedicated encryption key for DevSecOps CloudTrail and CloudWatch logs"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.cloudtrail_kms.json

  tags = {
    Name      = "DevSecOps CloudTrail KMS Key"
    ManagedBy = "Terraform"
    Purpose   = "CloudTrail and CloudWatch log encryption"
  }
}

resource "aws_kms_alias" "cloudtrail" {
  name          = "alias/devsecops-lab-cloudtrail"
  target_key_id = aws_kms_key.cloudtrail.key_id
}

# 30-day retention is intentional for this learning lab.
#checkov:skip=CKV_AWS_338:30-day retention is a deliberate cost-control choice for this temporary learning lab.
resource "aws_cloudwatch_log_group" "cloudtrail" {
  name              = local.log_group_name
  retention_in_days = 30
  kms_key_id        = aws_kms_key.cloudtrail.arn

  tags = {
    Name      = "DevSecOps CloudTrail Logs"
    ManagedBy = "Terraform"
    Purpose   = "CloudTrail event monitoring"
  }
}

# CloudTrail assumes this role to deliver events to CloudWatch Logs.
data "aws_iam_policy_document" "cloudtrail_logs_trust" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions = ["sts:AssumeRole"]
  }
}

resource "aws_iam_role" "cloudtrail_logs" {
  name               = "DevSecOpsCloudTrailCloudWatchRole"
  assume_role_policy = data.aws_iam_policy_document.cloudtrail_logs_trust.json

  tags = {
    ManagedBy = "Terraform"
    Purpose   = "CloudTrail CloudWatch delivery"
  }
}

data "aws_iam_policy_document" "cloudtrail_logs_delivery" {
  statement {
    sid    = "AllowCloudTrailLogDelivery"
    effect = "Allow"

    actions = [
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]

    resources = ["${aws_cloudwatch_log_group.cloudtrail.arn}:log-stream:*"]
  }
}

resource "aws_iam_role_policy" "cloudtrail_logs" {
  name   = "DevSecOpsCloudTrailCloudWatchDelivery"
  role   = aws_iam_role.cloudtrail_logs.id
  policy = data.aws_iam_policy_document.cloudtrail_logs_delivery.json
}

# Private S3 bucket for CloudTrail audit files.
# These four findings are intentionally deferred:
# SNS notifications, S3 event notifications, access logging, and replication.
#checkov:skip=CKV2_AWS_62:S3 notifications are deferred to avoid unnecessary or recursive event processing.
#checkov:skip=CKV_AWS_18:Separate S3 access-log destination is deferred for this learning lab.
#checkov:skip=CKV_AWS_144:Cross-region replication is deferred to avoid additional storage and transfer costs.
resource "aws_s3_bucket" "cloudtrail_logs" {
  bucket        = local.bucket_name
  force_destroy = false

  tags = {
    Name      = "DevSecOps CloudTrail Audit Logs"
    ManagedBy = "Terraform"
    Purpose   = "CloudTrail management event storage"
  }
}

resource "aws_s3_bucket_public_access_block" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.cloudtrail.arn
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id

  rule {
    id     = "expire-cloudtrail-logs-after-180-days"
    status = "Enabled"

    filter {}

    expiration {
      days = 180
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

data "aws_iam_policy_document" "cloudtrail_bucket" {
  statement {
    sid    = "AWSCloudTrailAclCheck"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.cloudtrail_logs.arn]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = [local.trail_arn]
    }
  }

  statement {
    sid    = "AWSCloudTrailWrite"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["cloudtrail.amazonaws.com"]
    }

    actions = ["s3:PutObject"]

    resources = [
      "${aws_s3_bucket.cloudtrail_logs.arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
    ]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"
      values   = [local.trail_arn]
    }
  }
}

resource "aws_s3_bucket_policy" "cloudtrail_logs" {
  bucket = aws_s3_bucket.cloudtrail_logs.id
  policy = data.aws_iam_policy_document.cloudtrail_bucket.json
}

# Multi-region management-event trail.
# SNS notification topic is deferred for this learning lab.
#checkov:skip=CKV_AWS_252:SNS notifications are deferred; CloudWatch Logs integration provides event monitoring.
resource "aws_cloudtrail" "management" {
  name                          = local.trail_name
  s3_bucket_name                = aws_s3_bucket.cloudtrail_logs.id
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_log_file_validation    = true
  enable_logging                = true

  kms_key_id = aws_kms_key.cloudtrail.arn

  cloud_watch_logs_group_arn = "${aws_cloudwatch_log_group.cloudtrail.arn}:*"
  cloud_watch_logs_role_arn  = aws_iam_role.cloudtrail_logs.arn

  event_selector {
    read_write_type           = "All"
    include_management_events = true
  }

  depends_on = [
    aws_s3_bucket_policy.cloudtrail_logs,
    aws_s3_bucket_server_side_encryption_configuration.cloudtrail_logs,
    aws_s3_bucket_public_access_block.cloudtrail_logs,
    aws_iam_role_policy.cloudtrail_logs
  ]

  tags = {
    Name      = "DevSecOps Management Trail"
    ManagedBy = "Terraform"
    Purpose   = "Security auditing across AWS regions"
  }
}

output "cloudtrail_name" {
  description = "Name of the multi-region CloudTrail"
  value       = aws_cloudtrail.management.name
}

output "cloudtrail_s3_bucket" {
  description = "S3 bucket storing CloudTrail audit logs"
  value       = aws_s3_bucket.cloudtrail_logs.bucket
}

output "cloudtrail_arn" {
  description = "ARN of the multi-region CloudTrail"
  value       = aws_cloudtrail.management.arn
}

output "cloudtrail_kms_key_arn" {
  description = "Dedicated KMS key ARN"
  value       = aws_kms_key.cloudtrail.arn
}

output "cloudtrail_log_group_name" {
  description = "CloudWatch log group receiving CloudTrail events"
  value       = aws_cloudwatch_log_group.cloudtrail.name
}
