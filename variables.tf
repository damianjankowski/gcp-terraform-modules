variable "name" {
  description = "Globally unique GCS bucket name (3–63 chars: lowercase letters, digits, hyphens). Changing it replaces the bucket: Terraform destroys it and creates a new one."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.name))
    error_message = "Bucket name must be 3–63 chars: lowercase letters, digits, or hyphens; it must start and end with a letter or digit."
  }

  validation {
    condition     = !startswith(var.name, "goog") && !strcontains(var.name, "google")
    error_message = "Bucket name can't start with \"goog\" or contain \"google\"."
  }
}

variable "project_id" {
  description = "GCP project ID that will own the bucket."
  type        = string
  nullable    = false
}

variable "location" {
  description = "GCS location. Use a multi-region (e.g. EU, US) or a region (e.g. europe-west1). Changing it replaces the bucket: Terraform destroys it and creates a new one."
  type        = string
}

variable "storage_class" {
  description = "Default storage class for objects in the bucket."
  type        = string
  default     = "STANDARD"

  validation {
    condition     = contains(["STANDARD", "NEARLINE", "COLDLINE", "ARCHIVE"], var.storage_class)
    error_message = "storage_class must be one of: STANDARD, NEARLINE, COLDLINE, ARCHIVE."
  }

  nullable = false
}

variable "versioning_enabled" {
  description = "Whether to enable object versioning. Strongly recommended for buckets holding Terraform state."
  type        = bool
  default     = true
  nullable    = false
}

variable "noncurrent_versions_to_keep" {
  description = "How many noncurrent versions of each object to keep; older ones are deleted. Null keeps all versions. When an object has no live version (it was deleted), one extra noncurrent version is kept."
  type        = number
  default     = null

  validation {
    condition     = try(var.noncurrent_versions_to_keep >= 1, var.noncurrent_versions_to_keep == null)
    error_message = "noncurrent_versions_to_keep must be null or at least 1."
  }
}

variable "soft_delete_retention_seconds" {
  description = "Soft delete retention in seconds: 0 disables it, otherwise 604800-7776000. Null keeps the server value. Keep it on for state buckets: only soft delete can restore objects from a deleted bucket."
  type        = number
  default     = 604800

  validation {
    condition     = try(var.soft_delete_retention_seconds == 0 || (var.soft_delete_retention_seconds >= 604800 && var.soft_delete_retention_seconds <= 7776000), var.soft_delete_retention_seconds == null)
    error_message = "soft_delete_retention_seconds must be null, 0, or between 604800 and 7776000."
  }
}

variable "kms_key_name" {
  description = "Cloud KMS key for default object encryption (CMEK). Null uses Google-managed keys. The Cloud Storage service agent needs roles/cloudkms.cryptoKeyEncrypterDecrypter on the key."
  type        = string
  default     = null
}

variable "labels" {
  description = "Labels applied to the bucket. Keys: lowercase letters, digits, underscores, or hyphens, starting with a letter. Values: the same characters, or empty. Both at most 63 chars."
  type        = map(string)
  default     = {}

  validation {
    condition     = alltrue([for k, v in var.labels : can(regex("^[a-z][a-z0-9_-]{0,62}$", k)) && can(regex("^[a-z0-9_-]{0,63}$", v))])
    error_message = "Label keys must start with a lowercase letter; keys and values may contain only lowercase letters, digits, underscores, or hyphens, and be at most 63 chars."
  }

  nullable = false
}

variable "force_destroy" {
  description = "If true, `terraform destroy` will delete the bucket even if it contains objects. This also applies when a change to `name` or `location` replaces the bucket. Keep false for state buckets: then that destroy fails while the bucket has objects."
  type        = bool
  default     = false
  nullable    = false
}
