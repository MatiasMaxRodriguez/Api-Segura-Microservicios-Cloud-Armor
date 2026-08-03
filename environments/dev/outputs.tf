output "api_entrypoint_ip" {
  value       = module.load_balancer.external_ip
  description = "Punto de entrada único de la API (Dirección IP Pública del Cloud Load Balancer protegido por Cloud Armor)."
}

output "users_service_internal_uri" {
  value       = module.users_service.service_uri
  description = "URI interna del microservicio users-service (no accesible directamente desde internet)."
}

output "orders_service_internal_uri" {
  value       = module.orders_service.service_uri
  description = "URI interna del microservicio orders-service (no accesible directamente desde internet)."
}

output "cloud_armor_policy_name" {
  value       = module.cloud_armor.policy_name
  description = "Nombre de la política WAF Cloud Armor aplicada."
}

output "vpc_connector_name" {
  value       = module.vpc.connector_name
  description = "Nombre del Serverless VPC Access Connector."
}
