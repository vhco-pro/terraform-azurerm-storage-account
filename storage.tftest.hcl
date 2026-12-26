mock_provider "azurerm" {
  mock_resource "azurerm_storage_account" {
    defaults = { id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-rg/providers/Microsoft.Storage/storageAccounts/examplestorage" }
  }
}

variables {
  name = "examplestorage"
  resource_group = {
    name     = "example-rg"
    location = "westeurope"
    tags     = { owner = "example-team" }
  }
}

run "secure_defaults" {
  command = apply
  assert {
    condition     = azurerm_storage_account.this.network_rules[0].default_action == "Deny" && toset(azurerm_storage_account.this.network_rules[0].bypass) == toset(["None"])
    error_message = "Private defaults must deny public access and trusted-service bypass."
  }
  assert {
    condition     = !azurerm_storage_account.this.public_network_access_enabled && !azurerm_storage_account.this.shared_access_key_enabled && !azurerm_storage_account.this.allow_nested_items_to_be_public
    error_message = "Public access, shared key authentication and public blobs must be disabled by default."
  }
  assert {
    condition     = azurerm_storage_account.this.infrastructure_encryption_enabled && azurerm_storage_account.this.https_traffic_only_enabled && azurerm_storage_account.this.min_tls_version == "TLS1_2" && azurerm_storage_account.this.blob_properties[0].versioning_enabled
    error_message = "Secure transport and blob versioning must be enabled."
  }
}

run "optional_resources" {
  command = apply
  variables {
    containers   = ["data"]
    file_shares  = { files = 50 }
    lock_enabled = true
    private_endpoints = {
      blob = {
        subnet_id            = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-rg/providers/Microsoft.Network/virtualNetworks/example-vnet/subnets/private-endpoints"
        private_dns_zone_ids = ["/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-rg/providers/Microsoft.Network/privateDnsZones/privatelink.blob.core.windows.net"]
      }
    }
    log_analytics_workspace_id = "/subscriptions/00000000-0000-0000-0000-000000000001/resourceGroups/example-rg/providers/Microsoft.OperationalInsights/workspaces/example"
    role_assignments = {
      reader = { principal_id = "00000000-0000-0000-0000-000000000003", role_definition_name = "Storage Blob Data Reader" }
    }
  }
  assert {
    condition     = azurerm_storage_container.this["data"].container_access_type == "private" && azurerm_storage_share.this["files"].quota == 50
    error_message = "Storage containers and file shares must honor the requested private configuration."
  }
  assert {
    condition     = contains(azurerm_private_endpoint.storage["blob"].private_service_connection[0].subresource_names, "blob") && azurerm_management_lock.storage[0].lock_level == "CanNotDelete"
    error_message = "Private endpoint and optional deletion lock must be configured."
  }
  assert {
    condition     = azurerm_role_assignment.storage["reader"].scope == output.storage_account_id && length(azurerm_monitor_diagnostic_setting.storage) == 4
    error_message = "Role assignment must be scoped to the storage account."
  }
}
