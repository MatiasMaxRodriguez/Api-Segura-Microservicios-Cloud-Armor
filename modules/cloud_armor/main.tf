# ----------------------------------------------------------------------------------------------------------------------
# Módulo Cloud Armor - Política de Seguridad WAF, Mitigación DDoS y Reglas OWASP
# ----------------------------------------------------------------------------------------------------------------------

resource "google_compute_security_policy" "sec_policy" {
  name        = var.policy_name
  project     = var.project_id
  description = "Política de seguridad Cloud Armor WAF para API de Microservicios"

  # Regla 100: Protección contra SQL Injection (OWASP CRS)
  rule {
    action      = "deny(403)"
    priority    = 100
    description = "Bloquear ataques de SQL Injection"

    match {
      expr {
        expression = "evaluatePreconfiguredWaf('sqli-v33-stable')"
      }
    }
  }

  # Regla 200: Protección contra Cross-Site Scripting (OWASP CRS)
  rule {
    action      = "deny(403)"
    priority    = 200
    description = "Bloquear ataques de Cross-Site Scripting (XSS)"

    match {
      expr {
        expression = "evaluatePreconfiguredWaf('xss-v33-stable')"
      }
    }
  }

  # Regla 300: Control de Tasa (Rate Limiting) para mitigación de DDoS L7
  rule {
    action      = "rate_based_ban"
    priority    = 300
    description = "Mitigación de DDoS L7 mediante Rate Limiting por IP"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }

    rate_limit_options {
      conform_action = "allow"
      exceed_action  = "deny(429)"

      rate_limit_threshold {
        count        = var.rate_limit_count
        interval_sec = var.rate_limit_interval_sec
      }

      ban_threshold {
        count        = var.ban_threshold_count
        interval_sec = var.ban_threshold_interval_sec
      }

      ban_duration_sec = var.ban_duration_sec
      enforce_on_key   = "IP"
    }
  }

  # Regla por defecto: Permitir resto de tráfico
  rule {
    action      = "allow"
    priority    = 2147483647
    description = "Regla por defecto - Permitir tráfico legítimo"

    match {
      versioned_expr = "SRC_IPS_V1"
      config {
        src_ip_ranges = ["*"]
      }
    }
  }
}
