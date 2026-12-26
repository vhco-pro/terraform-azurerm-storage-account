output "storage_account_id" {
  value       = azurerm_storage_account.this.id
  description = "Storage account ARM ID."
}
output "storage_account_name" {
  value       = azurerm_storage_account.this.name
  description = "Storage account name."
}
output "primary_blob_endpoint" {
  value       = azurerm_storage_account.this.primary_blob_endpoint
  description = "Blob service endpoint."
}
output "container_ids" {
  value       = { for name, container in azurerm_storage_container.this : name => container.id }
  description = "Private container IDs."
}
output "file_share_ids" {
  value       = { for name, share in azurerm_storage_share.this : name => share.id }
  description = "File share IDs."
}
output "private_endpoint_ids" {
  value       = { for name, endpoint in azurerm_private_endpoint.storage : name => endpoint.id }
  description = "Private endpoint IDs keyed by storage subresource."
}
