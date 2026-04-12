# Infraestructura - Microservices Taller 1

Este repositorio contiene la implementación de infraestructura como código para el taller.

## Qué incluye

- Terraform para Azure
- Separación por ambientes: dev, staging y prod
- Módulos reutilizables para:
	- resource group
	- networking
	- Azure Container Registry
	- Azure Kubernetes Service
	- storage
- Scripts de apoyo para backend, secretos y despliegue manual
- Pipeline de infraestructura en GitHub Actions

## Estructura

- `environments/dev`
- `environments/staging`
- `environments/prod`
- `modules/platform`
- `modules/resource-group`
- `modules/networking`
- `modules/acr`
- `modules/aks`
- `modules/storage`
- `scripts/`
- `.github/workflows/pipeline-infra.yml`

## Flujo recomendado

1. Crear el backend remoto con `scripts/setup-terraform-backend.sh`
2. Configurar secrets con `scripts/setup-github-secrets.sh`
3. Ejecutar `terraform plan` por ambiente
4. Promover cambios de `dev` a `staging` y luego a `prod`

## Qué se implementó para el taller

- Infraestructura declarativa en Terraform
- Red virtual y subredes
- ACR para imágenes de contenedores
- AKS para ejecutar los microservicios
- Storage para soporte de datos
- Automatización con pipeline de infraestructura

## Nota

Los archivos de ejemplo de variables contienen valores de referencia. Deben adaptarse al entorno real de Azure antes de ejecutar el despliegue.
