variable "name" {
  description = "Container registry name"
  type        = string
}

variable "location" {
  description = "Azure region"
  type        = string
}

variable "resource_group_name" {
  description = "Resource group name"
  type        = string
}

variable "sku" {
  description = "ACR SKU"
  type        = string
  default     = "Standard"
}

variable "tags" {
  description = "Tags applied to ACR"
  type        = map(string)
  default     = {}
}
