output "service_id" {
  value       = google_cloud_run_v2_service.service.id
  description = "ID único del servicio Cloud Run."
}

output "service_name" {
  value       = google_cloud_run_v2_service.service.name
  description = "Nombre del servicio Cloud Run."
}

output "service_uri" {
  value       = google_cloud_run_v2_service.service.uri
  description = "URI interna/directa del servicio Cloud Run."
}

output "service_account_email" {
  value       = "${google_service_account.sa.account_id}@${var.project_id}.iam.gserviceaccount.com"
  description = "Email estático de la Service Account asignada al microservicio (conocido en tiempo de plan)."
}
