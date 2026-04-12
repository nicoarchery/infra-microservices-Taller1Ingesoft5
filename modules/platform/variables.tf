variable "name_prefix" {
  description = "Short prefix used for Azure resources"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default     = {}
}

variable "address_space" {
  description = "Address space for the VNet"
  type        = list(string)
}

variable "aks_subnet_cidr" {
  description = "AKS subnet CIDR"
  type        = string
}

variable "apps_subnet_cidr" {
  description = "Applications subnet CIDR"
  type        = string
}

variable "private_endpoints_subnet_cidr" {
  description = "Private endpoints subnet CIDR"
  type        = string
}

variable "aks_node_count" {
  description = "Initial AKS node count"
  type        = number
}

variable "aks_vm_size" {
  description = "AKS VM size"
  type        = string
}

variable "kubernetes_version" {
  description = "AKS version"
  type        = string
  default     = null
}

variable "aks_sku_tier" {
  description = "AKS SKU tier"
  type        = string
  default     = "Free"
}

variable "aks_enable_auto_scaling" {
  description = "Enable autoscaling"
  type        = bool
  default     = false
}

variable "aks_min_count" {
  description = "Minimum nodes for autoscaling"
  type        = number
  default     = 1
}

variable "aks_max_count" {
  description = "Maximum nodes for autoscaling"
  type        = number
  default     = 3
}

variable "service_cidr" {
  description = "Kubernetes service CIDR"
  type        = string
  default     = "10.0.0.0/16"
}

variable "dns_service_ip" {
  description = "Kubernetes DNS service IP"
  type        = string
  default     = "10.0.0.10"
}

variable "docker_bridge_cidr" {
  description = "Docker bridge CIDR"
  type        = string
  default     = "172.17.0.1/16"
}

variable "admin_username" {
  description = "AKS Linux admin username"
  type        = string
  default     = "azureuser"
}

variable "acr_sku" {
  description = "ACR SKU"
  type        = string
  default     = "Standard"
}

variable "storage_container_name" {
  description = "Blob container name"
  type        = string
  default     = "app-data"
}
