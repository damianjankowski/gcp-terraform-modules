resource "google_storage_bucket" "this" {
  name     = var.name
  project  = var.project_id
  location = var.location

  storage_class = var.storage_class
  labels        = var.labels
  force_destroy = var.force_destroy

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = var.versioning_enabled
  }

  dynamic "lifecycle_rule" {
    for_each = var.noncurrent_versions_to_keep == null ? [] : [var.noncurrent_versions_to_keep]
    content {
      condition {
        # GCS counts the live version as a newer version, so +1 keeps N noncurrent ones.
        num_newer_versions = lifecycle_rule.value + 1
        with_state         = "ARCHIVED"
      }
      action {
        type = "Delete"
      }
    }
  }

  encryption {
    default_kms_key_name = var.kms_key_name

    customer_supplied_encryption_enforcement_config {
      restriction_mode = "FullyRestricted"
    }
  }

  dynamic "soft_delete_policy" {
    for_each = var.soft_delete_retention_seconds == null ? [] : [var.soft_delete_retention_seconds]
    content {
      retention_duration_seconds = soft_delete_policy.value
    }
  }
}
