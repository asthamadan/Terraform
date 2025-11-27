# Configure the Azure provider
provider "azurerm" {
  features {}
  subscription_id = var.subscription_id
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
resource "azurerm_public_ip" "public_ip" {
  name                = "${var.vm_name}-nic_public"
  location            = data.azurerm_resource_group.vm_rg.location
  resource_group_name = data.azurerm_resource_group.vm_rg.name
  allocation_method   = "Static"
  sku = "Standard"
}

# Create network interface for the VM
resource "azurerm_network_interface" "vm_nic" {
  name                = "${var.vm_name}-nic"
  location            = data.azurerm_resource_group.vm_rg.location
  resource_group_name = data.azurerm_resource_group.vm_rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = data.azurerm_subnet.existing.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id = azurerm_public_ip.public_ip.id
  
    
  }

  tags = var.tags
}
 

# Create Windows Server 2019 VM
resource "azurerm_windows_virtual_machine" "vm" {
  name                  = var.vm_name
  resource_group_name   = data.azurerm_resource_group.vm_rg.name
  location              = data.azurerm_resource_group.vm_rg.location
  size                  = var.vm_size
  admin_username        = var.admin_username
  admin_password        = var.admin_password
  network_interface_ids = [azurerm_network_interface.vm_nic.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2019-datacenter-gensecond"
    version   = "latest"
  }

  tags = var.tags
}
# Custom Script Extension to install Zabbix, Trend Micro, and CrowdStrike
resource "azurerm_virtual_machine_extension" "install_software" {
  name                 = "install-software"
  virtual_machine_id   = azurerm_windows_virtual_machine.vm.id
  publisher            = "Microsoft.Compute"
  type                 = "CustomScriptExtension"
  type_handler_version = "1.10"

  settings = <<SETTINGS
    {
      "script": "${base64encode(file("${path.module}/install_software.ps1"))}",
      "commandToExecute": "powershell -ExecutionPolicy Unrestricted -EncodedCommand ${base64encode(file("${path.module}/install_software.ps1"))}"
    }
  SETTINGS
}
# Output VM details
output "vm_private_ip" {
  description = "Private IP address of the VM"
  value       = azurerm_network_interface.vm_nic.private_ip_address
}

output "vm_name" {
  description = "Name of the VM"
  value       = azurerm_windows_virtual_machine.vm.name
}