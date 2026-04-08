variable "bucket_names" {
  description = "List of S3 bucket names to create."
  type        = list(string)
}

variable "transition_to_ia_after_days" {
  description = "Number of days before transitioning objects to STANDARD_IA."
  type        = number
  default     = 30
}

variable "tags" {
  description = "Additional tags applied to every bucket."
  type        = map(string)
  default     = {}
}
