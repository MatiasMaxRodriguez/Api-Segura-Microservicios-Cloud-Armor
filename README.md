# 🛡️ API de Microservicios Segura con Cloud Armor, Cloud Run y Terraform en GCP

Este repositorio contiene la arquitectura completa en **Terraform** para desplegar una API modular de microservicios en **Google Cloud Platform (GCP)** protegida detrás de un punto de entrada corporativo con **Cloud Armor WAF** y **Cloud Load Balancing (HTTPS)**.

---

## 🏛️ Diagrama de Arquitectura

```mermaid
graph TD
    User([Cliente / Internet]) -->|HTTPS:443| LB[Global External HTTPS Load Balancer]
    
    subgraph "Seguridad WAF"
        Armor[Cloud Armor Security Policy<br/>- Reglas SQLi & XSS OWASP<br/>- Rate Limiting<br/>- IP Blacklist/Whitelist]
    end
    
    LB --- Armor
    
    subgraph "Routing L7 (URL Map)"
        LB -->|/api/v1/users*| NEG_Users[Serverless NEG: Users]
        LB -->|/api/v1/orders*| NEG_Orders[Serverless NEG: Orders]
    end
    
    subgraph "GCP Project (VPC Privada)"
        subgraph "Ingress Control: Internal & Cloud Load Balancing Only"
            NEG_Users --> CR_Users[Cloud Run: users-service]
            NEG_Orders --> CR_Orders[Cloud Run: orders-service]
        end
        
        subgraph "Conectividad Privada"
            VPC[Custom VPC + Subnets]
            VPCC[Serverless VPC Access Connector]
            CR_Users --> VPCC
            CR_Orders --> VPCC
            VPCC --> VPC
        end
        
        subgraph "Gestión de Secretos & IAM"
            SM[Secret Manager<br/>- DB_PASSWORD<br/>- JWT_SECRET]
            CR_Users -.->|IAM: Secret Accessor| SM
            CR_Orders -.->|IAM: Secret Accessor| SM
        end
    end
```

---

## 🚀 Componentes Clave

| Componente | Función en la Arquitectura | Seguridad / Mejor Práctica |
|---|---|---|
| **Cloud Load Balancing** | Punto de entrada global único para la API con enrutamiento L7 (`/api/v1/users*`, `/api/v1/orders*`). | Oculta la topología interna y consolida el tráfico. |
| **Cloud Armor** | Firewall de Aplicaciones Web (WAF) e inspección de peticiones. | Reglas preconfiguradas OWASP (SQL Injection, XSS) y Rate Limiting contra DDoS L7. |
| **Cloud Run** | Alojamiento serverless de los microservicios (`users-service`, `orders-service`). | **Serverless Ingress Control**: `ingress = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCING"` bloquea cualquier acceso directo de internet. |
| **Serverless VPC Access Connector** | Permite que los microservicios en Cloud Run se comuniquen privadamente con recursos dentro de la VPC. | Tráfico interno sin salir a internet. |
| **Secret Manager** | Almacenamiento seguro de secretos (`DB_PASSWORD`, `JWT_SECRET`). | Inyección dinámica de variables de entorno y asignación IAM de Mínimo Privilegio (*Secret Accessor*). |

---

## 📂 Estructura del Repositorio

```text
.
├── AGENTS.md                          # Guía de estándares e instrucciones para IA y Devs
├── README.md                          # Documentación del proyecto
│
├── modules/                           # Módulos Terraform Reutilizables
│   ├── vpc/                           # Custom VPC, Subnets y Serverless VPC Connector
│   ├── cloud_armor/                   # Política WAF (SQLi, XSS, Rate Limiting)
│   ├── secret_manager/                # Secretos e inyección de permisos IAM
│   ├── cloud_run/                     # Despliegue de microservicios Cloud Run privados
│   └── load_balancer/                 # External HTTP(S) LB + Serverless NEGs + Path Routing
│
└── environments/                      # Entornos de Ejecución
    └── dev/                           # Entorno de Desarrollo
        ├── main.tf                    # Orquestación de los 5 módulos
        ├── variables.tf               # Definición de variables
        ├── outputs.tf                 # IP pública y URIs internas
        ├── providers.tf               # Configuración del proveedor de GCP
        ├── versions.tf                # Control de versiones (Terraform >= 1.5.0)
        ├── backend.tf                 # Configuración de estado remoto en GCS
        └── terraform.tfvars.example   # Ejemplo de variables de configuración
```

---

## 🛠️ Instrucciones de Despliegue

### 1. Requisitos Previos
* Tener instalado [Terraform](https://developer.hashicorp.com/terraform/downloads) `>= 1.5.0`.
* Tener instalado el SDK de Google Cloud (`gcloud`).
* Autenticarse en Google Cloud:
  ```bash
  gcloud auth login
  gcloud auth application-default login
  ```

### 2. Configuración de Variables
Acceder al entorno de desarrollo y crear el archivo `terraform.tfvars`:
```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
```
Editar `terraform.tfvars` con el ID de tu proyecto de GCP (`project_id`).

### 3. Ejecución de Terraform
```bash
# Inicializar proveedores y módulos
terraform init

# Validar formato y sintaxis
terraform fmt -recursive
terraform validate

# Generar el plan de ejecución
terraform plan

# Aplicar los cambios en GCP
terraform apply
```

---

## 🧪 Verificación y Pruebas

Una vez completado el `terraform apply`, obtendrás la dirección IP del Load Balancer (`api_entrypoint_ip`):

```bash
# Probar endpoint de usuarios
curl -i http://<API_ENTRYPOINT_IP>/api/v1/users

# Probar endpoint de órdenes
curl -i http://<API_ENTRYPOINT_IP>/api/v1/orders

# Probar protección Cloud Armor WAF (Simulación de ataque SQL Injection)
curl -i "http://<API_ENTRYPOINT_IP>/api/v1/users?id=1%20OR%201=1"
# Respuesta esperada: HTTP 403 Forbidden (Bloqueado por Cloud Armor)
```
