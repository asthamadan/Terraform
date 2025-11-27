

output "key_vault_uri" {
  value = data.azurerm_key_vault.existing.vault_uri
}

output "admin_password_secret_id" {
  value = azurerm_key_vault_secret.admin_pass.id
  description = "ID of the Key Vault secret containing the admin password"
}