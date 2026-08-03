# ----------------------------------------------------------------------------------------------------------------------
# Módulo Secret Manager - Gestión de Secretos e Inyección de Permisos IAM
# ----------------------------------------------------------------------------------------------------------------------

# Extraemos únicamente el conjunto de nombres (claves) de los secretos de forma no sensible para for_each
locals {
  secret_keys = toset(nonsensitive(keys(var.secrets)))
}

# Creación de los contenedores de secreto en Secret Manager
resource "google_secret_manager_secret" "secret" {
  for_each  = local.secret_keys
  secret_id = each.key
  project   = var.project_id

  replication {
    auto {}
  }
}

# Creación de las versiones de secreto con el valor sensible correspondiente
resource "google_secret_manager_secret_version" "secret_version" {
  for_each    = local.secret_keys
  secret      = google_secret_manager_secret.secret[each.key].id
  secret_data = var.secrets[each.key]
}

# Matriz de permisos IAM para permitir a las Service Accounts de Cloud Run leer los secretos
locals {
  sa_secret_pairs = flatten([
    for secret_key in local.secret_keys : [
      for sa_email in var.service_account_emails : {
        secret_key = secret_key
        sa_email   = sa_email
      }
    ]
  ])
}

resource "google_secret_manager_secret_iam_member" "secret_accessor" {
  for_each = {
    for pair in local.sa_secret_pairs : "${pair.secret_key}-${pair.sa_email}" => pair
  }

  project   = var.project_id
  secret_id = google_secret_manager_secret.secret[each.value.secret_key].secret_id
  role      = "roles/secretmanager.secretAccessor"
  member    = "serviceAccount:${each.value.sa_email}"
}
