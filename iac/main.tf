# =====================================================
# main.tf — Infraestructura como Codigo (IaC) - EcoVerde
# Ejemplo didactico con el proveedor local de Terraform.
# Genera un archivo de documentacion de infraestructura
# versionado junto con el resto del proyecto, sin requerir
# servicios en la nube ni costos asociados.
# =====================================================


terraform {
  required_providers {
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

resource "local_file" "documentacion_infra_ecoverde" {
  filename = "${path.module}/infra-ecoverde-generada.txt"
  content  = <<-EOT
    Infraestructura documentada como codigo - EcoVerde Antioquia S.A.S.
    Componente: DevOps y Contenedores - ADSO SENA
    Servicios declarados: web (Nginx + HTML institucional), portainer.
    Orquestacion: Docker Compose (compose.yml).
    Despliegue declarativo adicional: Kubernetes (k8s/deployment.yaml, k8s/service.yaml).
  EOT
}

output "archivo_generado" {
  description = "Ruta del archivo de documentacion de infraestructura generado por Terraform"
  value       = local_file.documentacion_infra_ecoverde.filename
}
