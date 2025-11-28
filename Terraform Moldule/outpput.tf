output "key_vault_uri" {
  value = azurerm_key_vault.key_vault
}

output "admin_password" {
  value     = random_password.admin_pass.result
  sensitive = true
}