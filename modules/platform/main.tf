resource "random_string" "suffix" {
  length  = 4
  upper   = false
  special = false
  numeric = true
}

locals {
  base_name = lower(replace("${var.name_prefix}${var.environment}${random_string.suffix.result}", "/[^0-9a-z]/", ""))

  resource_group_name = "${var.name_prefix}-${var.environment}-rg"
  vnet_name           = "${var.name_prefix}-${var.environment}-vnet"
  acr_name            = substr(local.base_name, 0, 24)
  storage_name        = substr(local.base_name, 0, 24)
  aks_name            = "${var.name_prefix}-${var.environment}-aks"
  dns_prefix          = "${var.name_prefix}-${var.environment}"
}

module "resource_group" {
  source   = "../resource-group"
  name     = local.resource_group_name
  location = var.location
  tags     = var.tags
}

module "networking" {
  source                        = "../networking"
  location                      = var.location
  resource_group_name           = module.resource_group.name
  vnet_name                     = local.vnet_name
  address_space                 = var.address_space
  aks_subnet_name               = "${var.name_prefix}-${var.environment}-aks-snet"
  aks_subnet_cidr               = var.aks_subnet_cidr
  apps_subnet_name              = "${var.name_prefix}-${var.environment}-apps-snet"
  apps_subnet_cidr              = var.apps_subnet_cidr
  private_endpoints_subnet_name = "${var.name_prefix}-${var.environment}-pe-snet"
  private_endpoints_subnet_cidr = var.private_endpoints_subnet_cidr
  tags                          = var.tags
}

module "acr" {
  source              = "../acr"
  name                = local.acr_name
  location            = var.location
  resource_group_name = module.resource_group.name
  sku                 = var.acr_sku
  tags                = var.tags
}

module "storage" {
  source              = "../storage"
  name                = local.storage_name
  location            = var.location
  resource_group_name = module.resource_group.name
  container_name      = var.storage_container_name
  tags                = var.tags
}

module "aks" {
  source              = "../aks"
  name                = local.aks_name
  location            = var.location
  resource_group_name = module.resource_group.name
  dns_prefix          = local.dns_prefix
  kubernetes_version  = var.kubernetes_version
  sku_tier            = var.aks_sku_tier
  node_count          = var.aks_node_count
  vm_size             = var.aks_vm_size
  subnet_id           = module.networking.aks_subnet_id
  acr_id              = module.acr.id
  admin_username      = var.admin_username
  enable_auto_scaling = var.aks_enable_auto_scaling
  min_count           = var.aks_min_count
  max_count           = var.aks_max_count
  service_cidr        = var.service_cidr
  dns_service_ip      = var.dns_service_ip
  docker_bridge_cidr  = var.docker_bridge_cidr
  tags                = var.tags
}
