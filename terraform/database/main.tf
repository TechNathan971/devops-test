resource "google_sql_database_instance" "db" {
  name                = "site-db"
  database_version    = "MYSQL_8_0"
  region              = var.region
  deletion_protection = false
  settings {
    tier    = "db-f1-micro"
    edition = "ENTERPRISE"
    backup_configuration {
      enabled            = true
      binary_log_enabled = true
      start_time         = "02:00"
    }
  }
}
resource "google_sql_database" "main" {
  name     = var.db_name
  instance = google_sql_database_instance.db.name
}
resource "google_sql_user" "app" {
  name     = var.db_user
  instance = google_sql_database_instance.db.name
  password = var.db_password
}