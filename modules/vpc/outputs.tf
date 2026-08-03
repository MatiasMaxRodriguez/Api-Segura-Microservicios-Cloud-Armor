output "network_id" {
  value       = google_compute_network.vpc.id
  description = "ID de la red VPC creada."
}

output "network_name" {
  value       = google_compute_network.vpc.name
  description = "Nombre de la red VPC."
}

output "subnet_id" {
  value       = google_compute_subnetwork.subnet.id
  description = "ID de la subred creada."
}

output "connector_id" {
  value       = google_vpc_access_connector.connector.id
  description = "ID del Serverless VPC Access Connector."
}

output "connector_name" {
  value       = google_vpc_access_connector.connector.name
  description = "Nombre del Serverless VPC Access Connector."
}
