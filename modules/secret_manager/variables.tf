variable "project_id" {
  type        = string
  description = "ID del proyecto GCP."
}

variable "secrets" {
  type        = map(string)
  description = "Mapa de pares clave-valor (secret_id => secret_value) a almacenar en Secret Manager."
}

variable "service_account_emails" {
  type        = list(string)
  description = "Lista de emails de Service Accounts a las que conceder permisos de lectura de secretos (Secret Accessor)."
  default     = []
}
