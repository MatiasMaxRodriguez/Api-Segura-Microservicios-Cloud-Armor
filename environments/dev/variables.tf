variable "project_id" {
  type        = string
  description = "ID del proyecto de GCP."
}

variable "region" {
  type        = string
  description = "Región de despliegue principal en GCP."
  default     = "us-central1"
}

variable "environment" {
  type        = string
  description = "Nombre del entorno (dev, staging, prod)."
  default     = "dev"
}

variable "secrets" {
  type        = map(string)
  description = "Secretos a almacenar en Secret Manager."
  sensitive   = true
  default = {
    "db-password" = "SuperSecretPassword123!"
    "jwt-secret"  = "MySuperSecretJwtTokenKey2026"
  }
}
