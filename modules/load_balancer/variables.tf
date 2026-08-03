variable "project_id" {
  type        = string
  description = "ID del proyecto GCP."
}

variable "region" {
  type        = string
  description = "Región GCP donde se alojan los Serverless NEGs."
  default     = "us-central1"
}

variable "lb_name" {
  type        = string
  description = "Nombre base del Load Balancer."
  default     = "api-gateway-lb"
}

variable "security_policy_id" {
  type        = string
  description = "ID de la política de seguridad Cloud Armor a asociar a los Backend Services."
}

variable "default_service_key" {
  type        = string
  description = "Clave del servicio por defecto dentro del mapa de servicios."
}

variable "services" {
  type = map(object({
    cloud_run_name = string
    paths          = list(string)
  }))
  description = "Mapa de servicios con su nombre de Cloud Run y lista de rutas asociadas."
}
