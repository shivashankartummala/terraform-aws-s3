variable "bucket_names" {
  description = "List of S3 bucket names to create."
  type        = list(string)
}

variable "transition_to_ia_after_days" {
  description = "Number of days before transitioning objects to STANDARD_IA."
  type        = number
  default     = 30
}

variable "bucket_specific_tags" {
  description = "Optional per-bucket tag overrides keyed by bucket name."
  type        = map(map(string))
  default     = {}
}

variable "protected_bucket_names" {
  description = "Bucket names protected from Terraform destroy operations."
  type        = set(string)
  default     = []
}

variable "tags" {
  description = "Additional tags applied to every bucket."
  type        = map(string)
  default     = {}
}
