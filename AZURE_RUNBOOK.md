# Runbook rápido para desplegar en Azure

Este runbook te deja listo para ejecutar `plan` y `apply` en tu cuenta de Azure.

## 1) Prerrequisitos

- Terraform >= 1.6
- Azure CLI (`az`)
- GitHub CLI (`gh`) si vas a cargar secrets automáticamente

## 2) Login en Azure

```bash
az login
az account set --subscription <TU_SUBSCRIPTION_ID>
az account show --query "{id:id, tenantId:tenantId}" -o table
```

## 3) Crear backend remoto de Terraform state

Desde este repo:

```bash
cd infra-microservices-Taller1Ingesoft5
./scripts/setup-terraform-backend.sh
```

## 4) Configurar variables por ambiente

### Dev

```bash
cd environments/dev
cp terraform.tfvars.example terraform.tfvars
# Edita terraform.tfvars y pon tu subscription real
```

### Staging

```bash
cd ../staging
cp terraform.tfvars.example terraform.tfvars
# Edita terraform.tfvars
```

### Prod

```bash
cd ../prod
cp terraform.tfvars.example terraform.tfvars
# Edita terraform.tfvars
```

## 5) Ejecutar plan local (dev)

```bash
cd ../dev
terraform init -backend=false
terraform validate
terraform plan -var="subscription_id=<TU_SUBSCRIPTION_ID>"
```

## 6) Inicializar backend remoto y workspace

```bash
cd ../dev
cat > backend.tf <<'EOF'
terraform {
  backend "azurerm" {
    resource_group_name  = "tfstate-rg"
    storage_account_name = "<NOMBRE_STORAGE_STATE>"
    container_name       = "tfstate"
    key                  = "dev/terraform.tfstate"
  }
}
EOF

terraform init
terraform workspace select dev || terraform workspace new dev
```

## 7) Apply en dev (manual inicial)

```bash
terraform apply -var="subscription_id=<TU_SUBSCRIPTION_ID>"
```

## 8) Obtener outputs útiles

```bash
terraform output
```

Busca especialmente:

- `aks_name`
- `resource_group_name`
- `acr_login_server`

## 9) Conectar kubectl con AKS

```bash
az aks get-credentials --resource-group <RG_OUTPUT> --name <AKS_OUTPUT> --overwrite-existing
kubectl get nodes
```

## 10) Cargar secrets para GitHub Actions

```bash
cd ../../
./scripts/setup-github-secrets.sh <owner/repo-infra>
```

## 11) Flujo recomendado después del primer apply

- `feature/*` y `fix/*` -> `develop`: validate + plan
- `develop` -> `staging`: apply staging
- `staging` -> `main`: aprobación + apply prod

## Notas

- El pipeline usa OIDC para backend remoto en `pipeline-infra.yml`.
- Si prefieres usar credenciales explícitas del provider, exporta:
  - `ARM_CLIENT_ID`
  - `ARM_CLIENT_SECRET`
  - `ARM_SUBSCRIPTION_ID`
  - `ARM_TENANT_ID`
