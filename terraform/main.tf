terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 6.0"
    }
  }
}
provider "google" {
  project = var.project_id
  region  = var.region
}
module "files" {
  source = "./storage"
  name   = var.bucket_name
  region = var.region
}
module "mydb" {
  source      = "./database"
  region      = var.region
  db_name     = var.db_name
  db_user     = var.db_user
  db_password = var.db_password
}
module "webapp" {
  source        = "./run"
  region        = var.region
  image         = var.image
  db_name       = var.db_name
  db_user       = var.db_user
  db_password   = var.db_password
  db_connection = module.mydb.connection
}
module "entrance" {
  source       = "./balancer"
  region       = var.region
  service_name = module.webapp.name
  bucket_name  = module.files.name
}