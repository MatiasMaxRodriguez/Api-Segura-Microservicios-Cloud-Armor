output "external_ip" {
  value       = google_compute_global_address.lb_ip.address
  description = "Dirección IP pública estática asignada al Load Balancer."
}

output "url_map_id" {
  value       = google_compute_url_map.url_map.id
  description = "ID del URL Map del Load Balancer."
}
