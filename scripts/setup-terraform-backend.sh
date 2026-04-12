#!/bin/bash
# Script para configurar backend remoto de Terraform en Azure Blob Storage

set -euo pipefail

RESOURCE_GROUP="tfstate-rg"
LOCATION="centralus"
STORAGE_ACCOUNT_PREFIX="tfstate"
CONTAINER_NAME="tfstate"

echo "=========================================="
echo "CONFIGURACIÓN DE BACKEND REMOTO PARA TERRAFORM"
echo "=========================================="
echo ""

if ! command -v az &> /dev/null; then
    echo "❌ Error: Azure CLI no está instalado"
    exit 1
fi

echo "Verificando login en Azure..."
az account show &>/dev/null || {
    echo "❌ No has iniciado sesión en Azure"
    echo "Ejecuta: az login"
    exit 1
}

SUBSCRIPTION_ID=$(az account show --query id -o tsv)
TENANT_ID=$(az account show --query tenantId -o tsv)

echo "✅ Autenticado en Azure"
echo "   Subscription: ${SUBSCRIPTION_ID:0:8}..."
echo "   Tenant: ${TENANT_ID:0:8}..."
echo ""

echo "=========================================="
echo "1. CREANDO RESOURCE GROUP"
echo "=========================================="
echo ""

GROUP_EXISTS=$(az group exists --name "$RESOURCE_GROUP")
if [ "$GROUP_EXISTS" = "true" ]; then
    echo "✅ Resource group '$RESOURCE_GROUP' ya existe"
else
    echo "Creando resource group '$RESOURCE_GROUP' en $LOCATION..."
    az group create \
        --name "$RESOURCE_GROUP" \
        --location "$LOCATION" \
        --subscription "$SUBSCRIPTION_ID" > /dev/null
    echo "✅ Resource group creado"
fi

echo ""
echo "=========================================="
echo "2. REGISTRANDO PROVIDER MICROSOFT.STORAGE"
echo "=========================================="
echo ""

az provider register \
    --namespace Microsoft.Storage \
    --subscription "$SUBSCRIPTION_ID" \
    --wait > /dev/null

echo "✅ Provider Microsoft.Storage registrado"

echo ""
echo "=========================================="
echo "3. CREANDO STORAGE ACCOUNT"
echo "=========================================="
echo ""

STORAGE_ACCOUNT_NAME="${STORAGE_ACCOUNT_PREFIX}${SUBSCRIPTION_ID:0:8}"
STORAGE_ACCOUNT_NAME=$(echo "$STORAGE_ACCOUNT_NAME" | tr '[:upper:]' '[:lower:]' | tr -d '-')
STORAGE_ACCOUNT_NAME="${STORAGE_ACCOUNT_NAME:0:24}"

echo "Nombre del storage account: $STORAGE_ACCOUNT_NAME"

STORAGE_ID="/subscriptions/${SUBSCRIPTION_ID}/resourceGroups/${RESOURCE_GROUP}/providers/Microsoft.Storage/storageAccounts/${STORAGE_ACCOUNT_NAME}"

if az rest --method get --uri "https://management.azure.com${STORAGE_ID}?api-version=2023-05-01" &>/dev/null; then
    echo "✅ Storage account '$STORAGE_ACCOUNT_NAME' ya existe"
else
    echo "Creando storage account por ARM REST..."
    az rest --method put \
        --uri "https://management.azure.com${STORAGE_ID}?api-version=2023-05-01" \
        --body "{\"sku\":{\"name\":\"Standard_LRS\"},\"kind\":\"StorageV2\",\"location\":\"${LOCATION}\",\"properties\":{\"minimumTlsVersion\":\"TLS1_2\",\"allowBlobPublicAccess\":false}}" \
        > /dev/null
    echo "✅ Storage account creado"
fi

echo ""
echo "=========================================="
echo "4. CREANDO CONTAINER DE BLOB"
echo "=========================================="
echo ""

echo "Creando/validando container '$CONTAINER_NAME' por ARM REST..."
az rest --method put \
    --uri "https://management.azure.com${STORAGE_ID}/blobServices/default/containers/${CONTAINER_NAME}?api-version=2023-05-01" \
    --body '{"properties":{"publicAccess":"None"}}' \
    > /dev/null

echo "✅ Container listo"

echo ""
echo "=========================================="
echo "5. CONFIGURANDO VERSIONADO DE ESTADO"
echo "=========================================="
echo ""

echo "Habilitando versionado de blobs por ARM REST..."
az rest --method patch \
    --uri "https://management.azure.com${STORAGE_ID}/blobServices/default?api-version=2023-05-01" \
    --body '{"properties":{"isVersioningEnabled":true,"deleteRetentionPolicy":{"enabled":true,"days":30},"restorePolicy":{"enabled":true,"days":14}}}' \
    > /dev/null

echo "✅ Versionado de estado habilitado"

# ==========================================
# MOSTRAR CONFIGURACIÓN FINAL
# ==========================================
echo ""
echo "=========================================="
echo "CONFIGURACIÓN COMPLETADA"
echo "=========================================="
echo ""
echo "Usa la siguiente configuración en tu backend de Terraform:"
echo ""
cat <<EOF
cat > backend.tf <<'BACKEND'
terraform {
  backend "azurerm" {
    resource_group_name  = "$RESOURCE_GROUP"
    storage_account_name = "$STORAGE_ACCOUNT_NAME"
    container_name       = "$CONTAINER_NAME"
    key                  = "prod/terraform.tfstate"
  }
}
BACKEND
EOF

echo ""
echo "Para workspaces diferentes, usa:"
echo "  - dev/terraform.tfstate"
echo "  - staging/terraform.tfstate"
echo "  - prod/terraform.tfstate"
echo ""
echo "Comando para inicializar:"
echo "  terraform init"
echo ""
echo "Información del storage:"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  Storage Account: $STORAGE_ACCOUNT_NAME"
echo "  Container: $CONTAINER_NAME"
