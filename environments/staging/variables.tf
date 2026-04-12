variable "subscription_id" {
  description = "Azure subscription id"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
  default     = "centralus"
}

variable "name_prefix" {
  description = "Short prefix for Azure resources"
  type        = string
  default     = "mtt1"
}

variable "environment" {
  description = "Environment name"
  type        = string
  default     = "staging"
}

variable "tags" {
  description = "Common tags"
  type        = map(string)
  default = {
    project    = "microservices-taller1"
    managed_by = "terraform"
    course     = "ingesoft5"
  }
}

variable "address_space" {
  description = "VNet address space"
  type        = list(string)
  default     = ["10.20.0.0/16"]
}

variable "aks_subnet_cidr" {
  description = "AKS subnet CIDR"
  type        = string
  default     = "10.20.1.0/24"
}

variable "apps_subnet_cidr" {
  description = "Apps subnet CIDR"
  type        = string
  default     = "10.20.2.0/24"
}

variable "private_endpoints_subnet_cidr" {
  description = "Private endpoints subnet CIDR"
  type        = string
  default     = "10.20.3.0/24"
}

variable "aks_node_count" {
  description = "Initial AKS node count"
  type        = number
  default     = 2
}

variable "aks_vm_size" {
  description = "AKS VM size"
  type        = string
  default     = "Standard_D2s_v3"
}

variable "kubernetes_version" {
  description = "AKS version"
  type        = string
  default     = null
}

variable "aks_enable_auto_scaling" {
  description = "Enable autoscaling"
  type        = bool
  default     = true
}

variable "aks_min_count" {
  description = "Minimum node count"
  type        = number
  default     = 2
}

variable "aks_max_count" {
  description = "Maximum node count"
  type        = number
  default     = 3
}

variable "service_cidr" {
  description = "Kubernetes service CIDR"
  type        = string
  default     = "10.1.0.0/16"
}

variable "dns_service_ip" {
  description = "Kubernetes DNS service IP"
  type        = string
  default     = "10.1.0.10"
}

variable "docker_bridge_cidr" {
  description = "Docker bridge CIDR"
  type        = string
  default     = "172.18.0.1/16"
}

variable "admin_username" {
  description = "AKS admin username"
  type        = string
  default     = "azureuser"
}
