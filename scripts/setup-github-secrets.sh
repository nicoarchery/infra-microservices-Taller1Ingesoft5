#!/bin/bash
# Script para configurar los secrets necesarios en GitHub Actions
# Uso: ./setup-github-secrets.sh <nombre-del-repo>

set -e

REPO_NAME=${1:-"owner/microservices-demo"}

echo "=========================================="
echo "CONFIGURACIÓN DE SECRETS EN GITHUB"
echo "=========================================="
echo "Repositorio: $REPO_NAME"
echo ""

# Verificar que gh CLI está instalado
if ! command -v gh &> /dev/null; then
    echo "❌ Error: GitHub CLI (gh) no está instalado"
    echo "Instala con: sudo pacman -S github-cli"
    exit 1
fi

# Verificar autenticación
echo "Verificando autenticación con GitHub..."
gh auth status || exit 1

echo ""
echo "Este script te guiará para configurar los siguientes secrets:"
echo ""
echo "Para PIPELINE DE DESARROLLO (microservices-demo):"
echo "  - AZURE_CREDENTIALS"
echo "  - ACR_LOGIN_SERVER"
echo "  - ACR_USERNAME"
echo "  - ACR_PASSWORD"
echo "  - AKS_CLUSTER_NAME"
echo "  - AKS_RESOURCE_GROUP"
echo "  - ARM_SUBSCRIPTION_ID"
echo ""
echo "Para PIPELINE DE INFRAESTRUCTURA (microservices-demo-infra):"
echo "  - AZURE_CREDENTIALS"
echo "  - ARM_CLIENT_ID"
echo "  - ARM_CLIENT_SECRET"
echo "  - ARM_SUBSCRIPTION_ID"
echo "  - ARM_TENANT_ID"
echo ""

read -p "¿Continuar? (y/n): " confirm
if [[ $confirm != "y" ]]; then
    echo "Cancelado"
    exit 0
fi

# ==========================================
# SECRETS DE AZURE SERVICE PRINCIPAL
# ==========================================
echo ""
echo "=========================================="
echo "1. CONFIGURACIÓN DE AZURE CREDENTIALS"
echo "=========================================="
echo ""
echo "Primero, crea un Service Principal en Azure:"
echo ""
echo "   az ad sp create-for-rbac --name 'github-actions-sp' \\\"
echo "     --role contributor \\\"
echo "     --scopes /subscriptions/<subscription-id> \\\"
echo "     --sdk-auth"
echo ""
echo "Copia el JSON de salida y pégalo aquí (presiona Ctrl+D cuando termines):"

AZURE_CREDENTIALS=$(cat)

if [ -z "$AZURE_CREDENTIALS" ]; then
    echo "❌ No se proporcionaron credenciales"
    exit 1
fi

# Extraer valores del JSON
CLIENT_ID=$(echo "$AZURE_CREDENTIALS" | jq -r '.clientId')
CLIENT_SECRET=$(echo "$AZURE_CREDENTIALS" | jq -r '.clientSecret')
SUBSCRIPTION_ID=$(echo "$AZURE_CREDENTIALS" | jq -r '.subscriptionId')
TENANT_ID=$(echo "$AZURE_CREDENTIALS" | jq -r '.tenantId')

echo ""
echo "✅ Credenciales extraídas:"
echo "   Client ID: ${CLIENT_ID:0:8}..."
echo "   Subscription ID: ${SUBSCRIPTION_ID:0:8}..."
echo "   Tenant ID: ${TENANT_ID:0:8}..."

# ==========================================
# CONFIGURACIÓN DE ACR
# ==========================================
echo ""
echo "=========================================="
echo "2. CONFIGURACIÓN DE AZURE CONTAINER REGISTRY"
echo "=========================================="
echo ""

read -p "Nombre del Azure Container Registry (ej: myregistry): " ACR_NAME
ACR_LOGIN_SERVER="${ACR_NAME}.azurecr.io"

echo "Obteniendo credenciales de ACR..."
ACR_CREDENTIALS=$(az acr credential show --name "$ACR_NAME" 2>/dev/null) || {
    echo "❌ Error al obtener credenciales de ACR: $ACR_NAME"
    echo "Verifica que el ACR existe y tienes permisos"
    exit 1
}

ACR_USERNAME=$(echo "$ACR_CREDENTIALS" | jq -r '.username')
ACR_PASSWORD=$(echo "$ACR_CREDENTIALS" | jq -r '.passwords[0].value')

echo "✅ Credenciales de ACR obtenidas"

# ==========================================
# CONFIGURACIÓN DE AKS
# ==========================================
echo ""
echo "=========================================="
echo "3. CONFIGURACIÓN DE AKS"
echo "=========================================="
echo ""

read -p "Nombre del cluster AKS: " AKS_CLUSTER_NAME
read -p "Nombre del Resource Group de AKS: " AKS_RESOURCE_GROUP

echo "✅ Configuración de AKS capturada"

# ==========================================
# SUBIR SECRETS A GITHUB
# ==========================================
echo ""
echo "=========================================="
echo "4. SUBIENDO SECRETS A GITHUB"
echo "=========================================="
echo ""

echo "Subiendo AZURE_CREDENTIALS..."
echo "$AZURE_CREDENTIALS" | gh secret set AZURE_CREDENTIALS --repo "$REPO_NAME"

echo "Subiendo ACR_LOGIN_SERVER..."
echo "$ACR_LOGIN_SERVER" | gh secret set ACR_LOGIN_SERVER --repo "$REPO_NAME"

echo "Subiendo ACR_USERNAME..."
echo "$ACR_USERNAME" | gh secret set ACR_USERNAME --repo "$REPO_NAME"

echo "Subiendo ACR_PASSWORD..."
echo "$ACR_PASSWORD" | gh secret set ACR_PASSWORD --repo "$REPO_NAME"

echo "Subiendo AKS_CLUSTER_NAME..."
echo "$AKS_CLUSTER_NAME" | gh secret set AKS_CLUSTER_NAME --repo "$REPO_NAME"

echo "Subiendo AKS_RESOURCE_GROUP..."
echo "$AKS_RESOURCE_GROUP" | gh secret set AKS_RESOURCE_GROUP --repo "$REPO_NAME"

echo "Subiendo ARM_CLIENT_ID..."
echo "$CLIENT_ID" | gh secret set ARM_CLIENT_ID --repo "$REPO_NAME"

echo "Subiendo ARM_CLIENT_SECRET..."
echo "$CLIENT_SECRET" | gh secret set ARM_CLIENT_SECRET --repo "$REPO_NAME"

echo "Subiendo ARM_SUBSCRIPTION_ID..."
echo "$SUBSCRIPTION_ID" | gh secret set ARM_SUBSCRIPTION_ID --repo "$REPO_NAME"

echo "Subiendo ARM_TENANT_ID..."
echo "$TENANT_ID" | gh secret set ARM_TENANT_ID --repo "$REPO_NAME"

echo ""
echo "=========================================="
echo "✅ TODOS LOS SECRETS CONFIGURADOS"
echo "=========================================="
echo ""
echo "Secrets configurados en: $REPO_NAME"
echo ""
echo "Verifica con: gh secret list --repo $REPO_NAME"
