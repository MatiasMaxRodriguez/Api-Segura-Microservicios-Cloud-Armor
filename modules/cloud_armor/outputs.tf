output "policy_id" {
  value       = google_compute_security_policy.sec_policy.id
  description = "ID de la política de seguridad Cloud Armor."
}

output "policy_name" {
  value       = google_compute_security_policy.sec_policy.name
  description = "Nombre de la política de seguridad Cloud Armor."
}
