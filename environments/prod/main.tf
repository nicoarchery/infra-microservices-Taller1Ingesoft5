locals {
  effective_tags = merge(var.tags, {
    environment = var.environment
    region      = var.location
  })
}

module "platform" {
  source = "../../modules/platform"

  name_prefix                   = var.name_prefix
  environment                   = var.environment
  location                      = var.location
  tags                          = local.effective_tags
  address_space                 = var.address_space
  aks_subnet_cidr               = var.aks_subnet_cidr
  apps_subnet_cidr              = var.apps_subnet_cidr
  private_endpoints_subnet_cidr = var.private_endpoints_subnet_cidr
  aks_node_count                = var.aks_node_count
  aks_vm_size                   = var.aks_vm_size
  kubernetes_version            = var.kubernetes_version
  aks_sku_tier                  = "Standard"
  aks_enable_auto_scaling       = var.aks_enable_auto_scaling
  aks_min_count                 = var.aks_min_count
  aks_max_count                 = var.aks_max_count
  service_cidr                  = var.service_cidr
  dns_service_ip                = var.dns_service_ip
  docker_bridge_cidr            = var.docker_bridge_cidr
  admin_username                = var.admin_username
  storage_container_name        = "app-data"
}
