# ----------------------------------------------------------------------------------------------------------------------
# Módulo Global External HTTP(S) Load Balancer - Serverless NEGs & Path Routing
# ----------------------------------------------------------------------------------------------------------------------

# Dirección IP Externa Estática Global
resource "google_compute_global_address" "lb_ip" {
  name        = "${var.lb_name}-ip"
  project     = var.project_id
  description = "Dirección IP Pública Estática para la API de Microservicios"
}

# Serverless NEGs (Network Endpoint Groups) por cada servicio Cloud Run
resource "google_compute_region_network_endpoint_group" "serverless_neg" {
  for_each              = var.services
  name                  = "neg-${each.key}"
  project               = var.project_id
  region                = var.region
  network_endpoint_type = "SERVERLESS"

  cloud_run {
    service = each.value.cloud_run_name
  }
}

# Backend Services vinculados a Cloud Armor y Serverless NEGs
resource "google_compute_backend_service" "backend" {
  for_each              = var.services
  name                  = "backend-${each.key}"
  project               = var.project_id
  protocol              = "HTTP"
  port_name             = "http"
  timeout_sec           = 30
  load_balancing_scheme = "EXTERNAL_MANAGED"
  security_policy       = var.security_policy_id

  backend {
    group = google_compute_region_network_endpoint_group.serverless_neg[each.key].id
  }
}

# URL Map para enrutamiento por rutas L7 (/api/v1/users*, /api/v1/orders*)
resource "google_compute_url_map" "url_map" {
  name            = "${var.lb_name}-url-map"
  project         = var.project_id
  default_service = google_compute_backend_service.backend[var.default_service_key].id

  host_rule {
    hosts        = ["*"]
    path_matcher = "api-path-matcher"
  }

  path_matcher {
    name            = "api-path-matcher"
    default_service = google_compute_backend_service.backend[var.default_service_key].id

    dynamic "path_rule" {
      for_each = var.services
      content {
        paths   = path_rule.value.paths
        service = google_compute_backend_service.backend[path_rule.key].id
      }
    }
  }
}

# Target HTTP Proxy
resource "google_compute_target_http_proxy" "http_proxy" {
  name    = "${var.lb_name}-http-proxy"
  project = var.project_id
  url_map = google_compute_url_map.url_map.id
}

# Forwarding Rule (Puerto 80)
resource "google_compute_global_forwarding_rule" "http_forwarding_rule" {
  name                  = "${var.lb_name}-http-forwarding-rule"
  project               = var.project_id
  target                = google_compute_target_http_proxy.http_proxy.id
  ip_address            = google_compute_global_address.lb_ip.address
  port_range            = "80"
  load_balancing_scheme = "EXTERNAL_MANAGED"
}
