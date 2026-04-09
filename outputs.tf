output "bucket_names" {
  description = "Bucket names in deterministic order."
  value       = sort(keys(merge(aws_s3_bucket.standard, aws_s3_bucket.protected)))
}

output "bucket_arns" {
  description = "Bucket ARNs in the same order as bucket_names."
  value = [
    for name in sort(keys(merge(aws_s3_bucket.standard, aws_s3_bucket.protected))) :
    merge(aws_s3_bucket.standard, aws_s3_bucket.protected)[name].arn
  ]
}

output "bucket_name_arn_map" {
  description = "Map of bucket names to bucket ARNs."
  value = {
    for name, bucket in merge(aws_s3_bucket.standard, aws_s3_bucket.protected) :
    name => bucket.arn
  }
}
