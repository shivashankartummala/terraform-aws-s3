terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

locals {
  bucket_names           = toset(var.bucket_names)
  protected_bucket_names = setintersection(local.bucket_names, var.protected_bucket_names)
  standard_bucket_names  = setsubtract(local.bucket_names, local.protected_bucket_names)

  common_tags = merge(
    {
      ManagedBy = "Terraform"
      Module    = "terraform-aws-s3"
    },
    var.tags
  )

  bucket_tags = {
    for bucket_name in local.bucket_names :
    bucket_name => merge(
      local.common_tags,
      {
        Name = bucket_name
      },
      lookup(var.bucket_specific_tags, bucket_name, {})
    )
  }
}

resource "aws_s3_bucket" "standard" {
  for_each = local.standard_bucket_names

  bucket = each.value

  tags = local.bucket_tags[each.value]
}

resource "aws_s3_bucket" "protected" {
  for_each = local.protected_bucket_names

  bucket = each.value

  tags = local.bucket_tags[each.value]

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "this" {
  for_each = merge(aws_s3_bucket.standard, aws_s3_bucket.protected)

  bucket = each.value.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  for_each = merge(aws_s3_bucket.standard, aws_s3_bucket.protected)

  bucket = each.value.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  for_each = merge(aws_s3_bucket.standard, aws_s3_bucket.protected)

  bucket = each.value.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "this" {
  for_each = merge(aws_s3_bucket.standard, aws_s3_bucket.protected)

  bucket = each.value.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "this" {
  for_each = merge(aws_s3_bucket.standard, aws_s3_bucket.protected)

  bucket = each.value.id

  rule {
    id     = "transition-to-standard-ia"
    status = "Enabled"

    filter {}

    transition {
      days          = var.transition_to_ia_after_days
      storage_class = "STANDARD_IA"
    }
  }
}
