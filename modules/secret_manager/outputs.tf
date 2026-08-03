output "secret_ids" {
  value       = { for k, v in google_secret_manager_secret.secret : k => v.id }
  description = "Mapa de IDs de los secretos creados."
}

output "secret_names" {
  value       = { for k, v in google_secret_manager_secret.secret : k => v.secret_id }
  description = "Mapa de nombres de los secretos creados."
}
