# ----------------------------------------------------------------------------------------------------------------------
# Módulo VPC - Custom VPC, Subredes y Serverless VPC Access Connector
# ----------------------------------------------------------------------------------------------------------------------

resource "google_compute_network" "vpc" {
  name                    = var.vpc_name
  project                 = var.project_id
  auto_create_subnetworks = false
  description             = "VPC personalizada para arquitectura de microservicios"
}

resource "google_compute_subnetwork" "subnet" {
  name                     = "${var.vpc_name}-subnet-${var.region}"
  project                  = var.project_id
  region                   = var.region
  network                  = google_compute_network.vpc.id
  ip_cidr_range            = var.subnet_cidr
  private_ip_google_access = true
  description              = "Subred privada con Private Google Access activado"
}

# Connector de acceso VPC Serverless para comunicación privada desde Cloud Run
# NOTA: Los únicos machine_type soportados son: e2-standard-4 (default), f1-micro (legacy, no soportado en todas las regiones)
resource "google_vpc_access_connector" "connector" {
  name          = var.connector_name
  project       = var.project_id
  region        = var.region
  ip_cidr_range = var.connector_cidr
  network       = google_compute_network.vpc.name
  min_instances = 2
  max_instances = 3
  machine_type  = var.machine_type
}
