terraform {
  backend "gcs" {
    bucket = "nathan-state-7421"
    prefix = "devops-test"
  }
}
