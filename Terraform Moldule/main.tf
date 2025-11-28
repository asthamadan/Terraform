terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
  }

  backend "azurerm" {
    resource_group_name  = "Test_RG1"  # Adjust to your storage RG
    storage_account_name = "teststorageaccount7838"  # From your storage setup
    container_name       = "tfstate"
    key                  = "modular/prod/terraform.tfstate"
  }
}

provider "azurerm" {
  features {}
}
resource "azurerm_resource_group" "rg" {
  name     = var.resource_group_name
  location = var.location
}
# VNet Module
module "vnet" {
  source = "./module/vnet"
vnet_resource_group_name = var.Vnet_resource_group_name
  location           = var.location
  vnet_name          = var.vnet_name
  subnet_name = var.subnet_name
}

# Storage Module
module "storage" {
  source = "./module/storage"

  resource_group_name     = var.resource_group_name
  location                = var.location
  storage_account_name    = var.storage_account_name
  vm_name                 = var.vm_name
}

# Key Vault Module (for Windows passwords)
module "keyvault" {
  source = "./module/keyvault"

  resource_group_name = var.resource_group_name
  location           = var.location
  key_vault_name     = var.key_vault_name
}

# NAT Module
module "nat" {
  source = "./module/nat"

  resource_group_name = var.resource_group_name
  location           = var.location
  subnet_id          = module.vnet.subnet_id
  nat_gateway_name   = "${var.vm_name}-nat"
}

# Windows VM Module (2 instances using count)
module "windows_vms" {
  source = "./module/windows_vms"

  for_each = { for i in [1, 2] : i => i }

  resource_group_name   = var.resource_group_name
  location              = var.location
  vm_name               = var.vm_name
  admin_username        = var.admin_username
  admin_password        = module.keyvault.admin_password
  subnet_id             = module.vnet.subnet_id
  storage_blob_endpoint = module.storage.storage_blob_endpoint
  instance_index        = each.value
}

# Linux VM Module (1 instance)
module "linux_vms" {
  source = "./module/linux_vms"

  resource_group_name   = var.resource_group_name
  location              = var.location
  vm_name               = var.vm_name
  admin_username        = var.admin_username
  subnet_id             = module.vnet.subnet_id
  storage_blob_endpoint = module.storage.storage_blob_endpoint
}

