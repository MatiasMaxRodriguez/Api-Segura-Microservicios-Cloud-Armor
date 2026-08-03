variable "project_id" {
  type        = string
  description = "ID del proyecto GCP."
}

variable "region" {
  type        = string
  description = "Región GCP para el despliegue del servicio Cloud Run."
  default     = "us-central1"
}

variable "service_name" {
  type        = string
  description = "Nombre del servicio en Cloud Run."
}

variable "container_image" {
  type        = string
  description = "URI de la imagen de contenedor a desplegar (Artifact Registry / Container Registry / Docker Hub)."
  default     = "us-docker.pkg.dev/cloudrun/container/hello:latest"
}

variable "vpc_connector_id" {
  type        = string
  description = "ID completo del Serverless VPC Access Connector."
}

variable "cpu_limit" {
  type        = string
  description = "Límite de CPU por instancia."
  default     = "1000m"
}

variable "memory_limit" {
  type        = string
  description = "Límite de memoria RAM por instancia."
  default     = "512Mi"
}

variable "min_instances" {
  type        = number
  description = "Mínimo número de instancias (Warm instances)."
  default     = 0
}

variable "max_instances" {
  type        = number
  description = "Máximo número de instancias para autoescalado."
  default     = 10
}

variable "env_vars" {
  type        = map(string)
  description = "Mapa de variables de entorno estáticas."
  default     = {}
}

variable "secret_env_vars" {
  type = map(object({
    secret_id = string
    version   = string
  }))
  description = "Mapa de variables de entorno referenciadas desde Secret Manager."
  default     = {}
}
