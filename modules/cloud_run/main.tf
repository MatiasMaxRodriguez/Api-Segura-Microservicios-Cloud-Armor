# ----------------------------------------------------------------------------------------------------------------------
# Módulo Cloud Run - Microservicio Privado con Serverless Ingress Control y Secret Manager
# ----------------------------------------------------------------------------------------------------------------------

resource "google_service_account" "sa" {
  account_id   = "sa-${var.service_name}"
  display_name = "Service Account para Microservicio ${var.service_name}"
  project      = var.project_id
}

resource "google_cloud_run_v2_service" "service" {
  name     = var.service_name
  location = var.region
  project  = var.project_id

  # CONTROL DE INGRESO: Solo permite tráfico procedente del Cloud Load Balancer interno/global
  ingress = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"

  template {
    service_account = google_service_account.sa.email

    # Conectividad Privada a través del Serverless VPC Access Connector
    vpc_access {
      connector = var.vpc_connector_id
      egress    = "ALL_TRAFFIC"
    }

    containers {
      image = var.container_image

      resources {
        limits = {
          cpu    = var.cpu_limit
          memory = var.memory_limit
        }
      }

      # Variables de entorno estáticas
      dynamic "env" {
        for_each = var.env_vars
        content {
          name  = env.key
          value = env.value
        }
      }

      # Variables de entorno inyectadas desde Secret Manager
      dynamic "env" {
        for_each = var.secret_env_vars
        content {
          name = env.key
          value_source {
            secret_key_ref {
              secret  = env.value.secret_id
              version = env.value.version
            }
          }
        }
      }
    }

    scaling {
      min_instance_count = var.min_instances
      max_instance_count = var.max_instances
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }
}

# IAM Invoker para permitir invocar el microservicio únicamente a través del Load Balancer
resource "google_cloud_run_v2_service_iam_member" "invoker" {
  project  = google_cloud_run_v2_service.service.project
  location = google_cloud_run_v2_service.service.location
  name     = google_cloud_run_v2_service.service.name
  role     = "roles/run.invoker"
  member   = "allUsers"
}
