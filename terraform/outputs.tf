output "load_balancer_ip" {
  value = module.entrance.ip
}

output "app_url" {
  value = module.webapp.url
}