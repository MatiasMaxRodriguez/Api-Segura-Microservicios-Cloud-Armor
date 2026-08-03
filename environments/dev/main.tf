# ======================================================================================================
# Entorno de Desarrollo (DEV) - Orquestación de Módulos para API Segura de Microservicios
# ======================================================================================================

# Habilitación automática de APIs requeridas en el proyecto de Google Cloud
locals {
  gcp_services = [
    "compute.googleapis.com",
    "run.googleapis.com",
    "secretmanager.googleapis.com",
    "vpcaccess.googleapis.com",
    "iam.googleapis.com"
  ]
}

resource "google_project_service" "enabled_apis" {
  for_each           = toset(local.gcp_services)
  project            = var.project_id
  service            = each.value
  disable_on_destroy = false
}

# 1. Módulo de Red (VPC + Serverless VPC Access Connector)
module "vpc" {
  source         = "../../modules/vpc"
  project_id     = var.project_id
  region         = var.region
  vpc_name       = "api-vpc-dev"
  subnet_cidr    = "10.0.1.0/24"
  connector_name = "vpc-conn-dev-v3"
  connector_cidr = "10.8.0.0/28"
  machine_type   = "e2-standard-4"

  depends_on = [google_project_service.enabled_apis]
}

# 2. Módulo de WAF & Seguridad (Cloud Armor)
module "cloud_armor" {
  source                   = "../../modules/cloud_armor"
  project_id               = var.project_id
  policy_name              = "dev-cloud-armor-policy"
  rate_limit_count         = 100
  rate_limit_interval_sec = 60

  depends_on = [google_project_service.enabled_apis]
}

# 3. Microservicio 1: Users Service (Cloud Run)
module "users_service" {
  source           = "../../modules/cloud_run"
  project_id       = var.project_id
  region           = var.region
  service_name     = "users-service-dev"
  vpc_connector_id = module.vpc.connector_id
  container_image  = "us-docker.pkg.dev/cloudrun/container/hello:latest"

  env_vars = {
    "SERVICE_NAME" = "users-service"
    "ENV"          = var.environment
  }

  secret_env_vars = {
    "DB_PASSWORD" = {
      secret_id = "db-password"
      version   = "latest"
    }
  }

  depends_on = [google_project_service.enabled_apis]
}

# 4. Microservicio 2: Orders Service (Cloud Run)
module "orders_service" {
  source           = "../../modules/cloud_run"
  project_id       = var.project_id
  region           = var.region
  service_name     = "orders-service-dev"
  vpc_connector_id = module.vpc.connector_id
  container_image  = "us-docker.pkg.dev/cloudrun/container/hello:latest"

  env_vars = {
    "SERVICE_NAME" = "orders-service"
    "ENV"          = var.environment
  }

  secret_env_vars = {
    "JWT_SECRET" = {
      secret_id = "jwt-secret"
      version   = "latest"
    }
  }

  depends_on = [google_project_service.enabled_apis]
}

# 5. Módulo Secret Manager (Creación de secretos y asignación de IAM a Cloud Run)
module "secret_manager" {
  source     = "../../modules/secret_manager"
  project_id = var.project_id
  secrets    = var.secrets

  service_account_emails = [
    module.users_service.service_account_email,
    module.orders_service.service_account_email
  ]

  depends_on = [google_project_service.enabled_apis]
}

# 6. Balanceador de Carga Global HTTPS / HTTP con Cloud Armor & Serverless NEGs
module "load_balancer" {
  source              = "../../modules/load_balancer"
  project_id          = var.project_id
  region              = var.region
  lb_name             = "dev-api-lb"
  security_policy_id  = module.cloud_armor.policy_id
  default_service_key = "users"

  services = {
    "users" = {
      cloud_run_name = module.users_service.service_name
      paths          = ["/api/v1/users*"]
    }
    "orders" = {
      cloud_run_name = module.orders_service.service_name
      paths          = ["/api/v1/orders*"]
    }
  }

  depends_on = [google_project_service.enabled_apis]
}
