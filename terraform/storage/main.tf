resource "google_storage_bucket" "files" {
  name     = var.name
  location = var.region

  force_destroy               = true
  uniform_bucket_level_access = true

}
resource "google_storage_bucket_iam_member" "public" {
  bucket = google_storage_bucket.files.name
  role   = "roles/storage.objectViewer"
  member = "allUsers"

}