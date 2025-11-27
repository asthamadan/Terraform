variable "subscription_id" {
  type        = string
  description = "Azure subscription ID"
}
variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
  
}

variable "location" {
  description = "Azure region"
  type        = string
  
}

variable "vnet_resource_group_name" {
  type        = string
  description = "Name of the existing resource group"
}
variable "vnet_name" {
  type        = string
  description = "Name of the existing virtual network"
}
variable "subnet_name" {
  type        = string
  description = "Name of the existing subnet"
}
variable "vm_name" {
  description = "Name of the Windows VM"
  type        = string
  
}
variable "vm_size" {
  type        = string
  description = "Size of the virtual machine"
  default     = "Standard_D2s_v3"
}
variable "existing_key_vault_name" {
  type        = string
  description = "Name of the existing Key vault"
}
variable "existing_key_vault_rg_name" {
type = string 
description = "name of the existing key vault RG"
}
variable "key_vault_secret_name"{
    type = string
    description = "name of the existing key vault secret"
    default     = "admin-password"
}
variable "admin_username" {
  description = "Admin username for the VM"
  type        = string
  
}



variable "tags" {
  type        = map(string)
  description = "Tags to apply to resources"
  default     = {
    "NAME"              = "VM" 
    "AGENT"             = "YES" 

  }
}