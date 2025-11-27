terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
      }
}

provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
}
terraform {
  backend "azurerm" {
    resource_group_name  = "Test_RG1"  
    storage_account_name = "teststorageaccount7838"  
    container_name       = "tfstate"
    key                  = "prod/terraform.tfstate"  
    # Optional: Use access_key for auth (less secure; prefer SP)
    # access_key = "your-primary-access-key-from-output"
  }
}

# Data source for existing Key Vault
data "azurerm_key_vault" "existing" {
  name                = var.existing_key_vault_name
  resource_group_name = var.existing_key_vault_rg_name
}
resource "azurerm_key_vault_secret" "admin_pass" {
  name         = var.key_vault_secret_name
  value        = random_password.admin_pass.result
  key_vault_id = data.azurerm_key_vault.existing.id
  content_type = "password"
}


# Reference existing resource group for the VM
data "azurerm_resource_group" "vm_rg" {
  name = var.resource_group_name
}

# Reference existing resource group for the VNet
data "azurerm_resource_group" "vnet_rg" {
  name = var.vnet_resource_group_name
}
# Reference existing virtual network
data "azurerm_virtual_network" "existing" {
  name                = var.vnet_name
  resource_group_name = var.vnet_resource_group_name
}

# Reference existing subnet
data "azurerm_subnet" "existing" {
  name                 = var.subnet_name
  virtual_network_name = var.vnet_name
  resource_group_name  = var.vnet_resource_group_name
}

# Public IP
#resource "azurerm_public_ip" "public_ip" {
 # name                = "${var.vm_name}-public-ip"
 # location            = var.location
  #resource_group_name = var.resource_group_name
 # allocation_method   = "Dynamic"
#}


# Network Interface
resource "azurerm_network_interface" "nic" {
  name                = "${var.vm_name}-nic"
  location            = var.location
  resource_group_name = var.resource_group_name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.existing.id
    private_ip_address_allocation = "Dynamic"
    
  }
  tags = var.tags
}


#Generate a secure random password
resource "random_password" "admin_pass" {
  length           = 16
  special          = true
  override_special = "!#$%&*@-"
}
# Windows Virtual Machine
resource "azurerm_windows_virtual_machine" "vm" {
  name                  = var.vm_name
  resource_group_name   = var.resource_group_name
  location              = var.location
  size                  = var.vm_size 
  admin_username        = var.admin_username
  admin_password        = azurerm_key_vault_secret.admin_pass.value
  network_interface_ids = [azurerm_network_interface.nic.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "StandardSSD_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-Datacenter-Azure-Edition"
    version   = "latest"
  }

 }