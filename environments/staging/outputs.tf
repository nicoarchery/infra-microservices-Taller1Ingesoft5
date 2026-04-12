output "resource_group_name" {
  value = module.platform.resource_group_name
}

output "acr_login_server" {
  value = module.platform.acr_login_server
}

output "aks_name" {
  value = module.platform.aks_name
}

output "storage_account_name" {
  value = module.platform.storage_account_name
}

output "vnet_id" {
  value = module.platform.vnet_id
}
