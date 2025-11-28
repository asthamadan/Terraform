# Outputs
output "windows_vm_ips" {
  value = { for k, v in module.windows_vms : k => v.public_ip_address }
}

output "linux_vm_ip" {
  value = module.linux_vms
}

output "linux_ssh_private_key" {
  value     = module.linux_vms
  sensitive = true
}

output "key_vault_uri" {
  value = module.keyvault.key_vault_uri
}


output "windows_admin_password" {
  value     = module.keyvault.admin_password
  sensitive = true
}

output "windows_vm_names" {
  value = { for k, v in module.windows_vms : k => v.vm_name }
}

output "linux_vm_name" {
  value = module.linux_vms
}