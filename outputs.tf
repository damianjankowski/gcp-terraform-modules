output "name" {
  description = "Name of the GCS bucket."
  value       = google_storage_bucket.this.name
}

output "url" {
  description = "gs:// URL of the bucket (e.g. gs://my-bucket)."
  value       = google_storage_bucket.this.url
}

output "self_link" {
  description = "HTTPS self-link of the bucket."
  value       = google_storage_bucket.this.self_link
}
