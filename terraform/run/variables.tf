variable "region" {}
variable "image" {}
variable "db_name" {}
variable "db_user" {}
variable "db_password" {
  sensitive = true
}
variable "db_connection" {}
