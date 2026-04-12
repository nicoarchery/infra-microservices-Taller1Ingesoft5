output "resource_group_name" {
  value = module.resource_group.name
}

output "resource_group_id" {
  value = module.resource_group.id
}

output "vnet_id" {
  value = module.networking.vnet_id
}

output "aks_subnet_id" {
  value = module.networking.aks_subnet_id
}

output "apps_subnet_id" {
  value = module.networking.apps_subnet_id
}

output "acr_id" {
  value = module.acr.id
}

output "acr_login_server" {
  value = module.acr.login_server
}

output "storage_account_name" {
  value = module.storage.name
}

output "storage_container_name" {
  value = module.storage.container_name
}

output "aks_name" {
  value = module.aks.name
}

output "aks_host" {
  value     = module.aks.host
  sensitive = true
}

output "aks_private_key" {
  value     = module.aks.private_key
  sensitive = true
}
