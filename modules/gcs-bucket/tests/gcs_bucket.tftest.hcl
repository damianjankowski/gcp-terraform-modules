mock_provider "google" {}

variables {
  name       = "test-bucket-123"
  project_id = "test-project"
  location   = "EU"
}

run "secure_defaults" {
  command = plan

  assert {
    condition     = google_storage_bucket.this.uniform_bucket_level_access == true
    error_message = "Uniform bucket-level access must be on."
  }
  assert {
    condition     = google_storage_bucket.this.public_access_prevention == "enforced"
    error_message = "Public access prevention must be enforced."
  }
  assert {
    condition     = google_storage_bucket.this.versioning[0].enabled == true
    error_message = "Versioning must be on by default."
  }
  assert {
    condition     = length(google_storage_bucket.this.lifecycle_rule) == 0
    error_message = "No lifecycle rule unless requested."
  }
  assert {
    condition     = google_storage_bucket.this.encryption[0].customer_supplied_encryption_enforcement_config[0].restriction_mode == "FullyRestricted"
    error_message = "Customer-supplied encryption keys (CSEK) must be blocked."
  }
  assert {
    condition     = google_storage_bucket.this.encryption[0].default_kms_key_name == null
    error_message = "Google-managed keys by default."
  }
  assert {
    condition     = google_storage_bucket.this.soft_delete_policy[0].retention_duration_seconds == 604800
    error_message = "Soft delete must keep objects for 7 days by default."
  }
}

run "keeps_n_noncurrent_versions" {
  command = plan

  variables {
    noncurrent_versions_to_keep = 10
  }

  assert {
    condition     = one([for c in google_storage_bucket.this.lifecycle_rule[0].condition : c.num_newer_versions]) == 11
    error_message = "Lifecycle rule must keep 10 noncurrent versions (num_newer_versions counts the live version)."
  }
}

run "rejects_null_project_id" {
  command = plan

  variables {
    project_id = null
  }

  expect_failures = [var.project_id]
}

run "uses_cmek_when_set" {
  command = plan

  variables {
    kms_key_name = "projects/test-project/locations/europe/keyRings/test/cryptoKeys/test"
  }

  assert {
    condition     = google_storage_bucket.this.encryption[0].default_kms_key_name == "projects/test-project/locations/europe/keyRings/test/cryptoKeys/test"
    error_message = "The CMEK key must be the bucket's default key."
  }
  assert {
    condition     = google_storage_bucket.this.encryption[0].customer_supplied_encryption_enforcement_config[0].restriction_mode == "FullyRestricted"
    error_message = "CSEK must stay blocked when CMEK is used."
  }
}

run "rejects_bad_bucket_name" {
  command = plan

  variables {
    name = "Bad_Name"
  }

  expect_failures = [var.name]
}

run "rejects_goog_bucket_name" {
  command = plan

  variables {
    name = "goog-bucket-123"
  }

  expect_failures = [var.name]
}

run "rejects_bad_label" {
  command = plan

  variables {
    labels = { Owner = "me" }
  }

  expect_failures = [var.labels]
}

run "rejects_zero_versions" {
  command = plan

  variables {
    noncurrent_versions_to_keep = 0
  }

  expect_failures = [var.noncurrent_versions_to_keep]
}

run "rejects_bad_soft_delete" {
  command = plan

  variables {
    soft_delete_retention_seconds = 3600
  }

  expect_failures = [var.soft_delete_retention_seconds]
}
