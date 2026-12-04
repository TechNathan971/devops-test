resource "google_compute_global_address" "public_ip" {
  name = "web-ip"
}
resource "google_compute_region_network_endpoint_group" "cloudrun_link" {
  name                  = "web-cloudrun-link"
  region                = var.region
  network_endpoint_type = "SERVERLESS"

  cloud_run {
    service = var.service_name
  }
}

resource "google_compute_backend_service" "app_backend" {
  name                  = "web-app-backend"
  protocol              = "HTTP"
  load_balancing_scheme = "EXTERNAL_MANAGED"

  backend {
    group = google_compute_region_network_endpoint_group.cloudrun_link.id
  }
}

resource "google_compute_backend_bucket" "files_backend" {
  name        = "web-files-backend"
  bucket_name = var.bucket_name
}

resource "google_compute_url_map" "router" {
  name            = "web-router"
  default_service = google_compute_backend_service.app_backend.id

  host_rule {
    hosts        = ["*"]
    path_matcher = "my-paths"
  }

  path_matcher {
    name            = "my-paths"
    default_service = google_compute_backend_service.app_backend.id

    path_rule {
      paths   = ["/static/*"]
      service = google_compute_backend_bucket.files_backend.id
    }
  }
}

resource "google_compute_target_http_proxy" "door" {
  name    = "web-door"
  url_map = google_compute_url_map.router.id
}

resource "google_compute_global_forwarding_rule" "entry" {
  name                  = "web-entry"
  target                = google_compute_target_http_proxy.door.id
  port_range            = "80"
  ip_address            = google_compute_global_address.public_ip.address
  load_balancing_scheme = "EXTERNAL_MANAGED"
}