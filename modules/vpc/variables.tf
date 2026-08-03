variable "project_id" {
  type        = string
  description = "ID del proyecto de Google Cloud."
}

variable "region" {
  type        = string
  description = "Región de GCP donde se crearán los recursos de red."
  default     = "us-central1"
}

variable "vpc_name" {
  type        = string
  description = "Nombre de la red VPC personalizada."
  default     = "custom-vpc"
}

variable "subnet_cidr" {
  type        = string
  description = "Rango CIDR para la subred principal."
  default     = "10.0.1.0/24"
}

variable "connector_name" {
  type        = string
  description = "Nombre del Serverless VPC Access Connector."
  default     = "vpc-connector-dev"
}

variable "connector_cidr" {
  type        = string
  description = "Rango CIDR /28 reservado para el Serverless VPC Access Connector."
  default     = "10.8.0.0/28"
}

variable "machine_type" {
  type        = string
  description = "Tipo de máquina para las instancias del Serverless VPC Access Connector (e2-micro o e2-standard-4)."
  default     = "e2-standard-4"
}
