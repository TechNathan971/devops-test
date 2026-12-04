resource "google_cloud_run_v2_service" "app" {
  name                = "site-app"
  location            = var.region
  deletion_protection = false

  template {
    containers {
      image = var.image
      ports {
        container_port = 8080
      }
      env {
        name  = "APP_ENV"
        value = "prod"
      }
      env {
        name  = "DB_NAME"
        value = var.db_name
      }
      env {
        name  = "DB_USER"
        value = var.db_user
      }
      env {
        name  = "DB_PASSWORD"
        value = var.db_password
      }
      env {
        name  = "DB_SOCKET"
        value = "/cloudsql/${var.db_connection}"
      }
      volume_mounts {
        name       = "cloudsql"
        mount_path = "/cloudsql"
      }
    }
    volumes {
      name = "cloudsql"

      cloud_sql_instance {
        instances = [var.db_connection]
      }
    }
  }
  lifecycle {
    ignore_changes = [template[0].containers[0].image]
  }
}

resource "google_cloud_run_v2_service_iam_member" "public" {
  name     = google_cloud_run_v2_service.app.name
  location = var.region
  role     = "roles/run.invoker"
  member   = "allUsers"
}