output "bucket_names" {
  description = "Bucket names in deterministic order."
  value       = sort(keys(aws_s3_bucket.this))
}

output "bucket_arns" {
  description = "Bucket ARNs in the same order as bucket_names."
  value       = [for name in sort(keys(aws_s3_bucket.this)) : aws_s3_bucket.this[name].arn]
}

output "bucket_name_arn_map" {
  description = "Map of bucket names to bucket ARNs."
  value       = { for name, bucket in aws_s3_bucket.this : name => bucket.arn }
}
