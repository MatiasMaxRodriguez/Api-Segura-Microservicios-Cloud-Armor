variable "project_id" {
  type        = string
  description = "ID del proyecto GCP."
}

variable "policy_name" {
  type        = string
  description = "Nombre de la política de seguridad Cloud Armor."
  default     = "cloud-armor-waf-policy"
}

variable "rate_limit_count" {
  type        = number
  description = "Número máximo de peticiones permitidas dentro del intervalo."
  default     = 100
}

variable "rate_limit_interval_sec" {
  type        = number
  description = "Intervalo en segundos para evaluar el límite de peticiones."
  default     = 60
}

variable "ban_threshold_count" {
  type        = number
  description = "Número de peticiones excedidas para activar el baneo temporal de la IP."
  default     = 150
}

variable "ban_threshold_interval_sec" {
  type        = number
  description = "Intervalo en segundos para evaluar el umbral de baneo."
  default     = 60
}

variable "ban_duration_sec" {
  type        = number
  description = "Duración del baneo en segundos."
  default     = 300
}
