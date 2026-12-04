variable "project_id" {
  default = "project-id"
}
variable "region" {
  default = "us-central1"
}

variable "bucket_name" {
  default = "nathan-site-stuff-7421"
}

variable "db_name" {
  default = "site"
}

variable "db_user" {
  default = "siteuser"
}

variable "db_password" {
  sensitive = true
}

variable "image" {
  default = "us-docker.pkg.dev/cloudrun/container/hello"
}
