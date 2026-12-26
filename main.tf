# Keep trusted-service bypass disabled on the private endpoint default.
# Use Azure Monitor diagnostic settings below instead of classic Storage Analytics.
# Local redundancy and platform-managed keys are deliberate baseline choices.
# Review these storage policies by 2027-03-31.
#trivy:ignore:AZU-0010:exp:2027-03-31 trivy:ignore:AZU-0057:exp:2027-03-31 trivy:ignore:AZU-0058:exp:2027-03-31 trivy:ignore:AZU-0060:exp:2027-03-31
resource "azurerm_storage_account" "this" {
  name                              = var.name
  resource_group_name               = var.resource_group.name
  location                          = var.resource_group.location
  account_tier                      = "Standard"
  account_kind                      = "StorageV2"
  account_replication_type          = var.replication_type
  https_traffic_only_enabled        = true
  infrastructure_encryption_enabled = true
  min_tls_version                   = "TLS1_2"
  allow_nested_items_to_be_public   = false
  public_network_access_enabled     = var.public_network_access_enabled
  shared_access_key_enabled         = var.shared_access_key_enabled
  default_to_oauth_authentication   = !var.shared_access_key_enabled
  tags                              = merge(var.resource_group.tags, var.tags, { managed-by = "terraform" })

  network_rules {
    default_action             = "Deny"
    bypass                     = var.network_rules.bypass
    ip_rules                   = var.network_rules.ip_rules
    virtual_network_subnet_ids = var.network_rules.virtual_network_subnet_ids
  }

  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = var.retention_days
    }
    container_delete_retention_policy {
      days = var.retention_days
    }
  }

  dynamic "identity" {
    for_each = var.system_assigned_identity_enabled ? [1] : []
    content {
      type = "SystemAssigned"
    }
  }
}

resource "azurerm_storage_container" "this" {
  for_each              = var.containers
  name                  = each.key
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"
}

resource "azurerm_storage_share" "this" {
  for_each           = var.file_shares
  name               = each.key
  storage_account_id = azurerm_storage_account.this.id
  quota              = each.value
}

resource "azurerm_private_endpoint" "storage" {
  for_each            = var.private_endpoints
  name                = "${var.name}-${each.key}-pe"
  location            = coalesce(each.value.location, var.resource_group.location)
  resource_group_name = var.resource_group.name
  subnet_id           = each.value.subnet_id
  tags                = azurerm_storage_account.this.tags

  private_service_connection {
    name                           = "${var.name}-${each.key}"
    private_connection_resource_id = azurerm_storage_account.this.id
    subresource_names              = [each.key]
    is_manual_connection           = false
  }

  dynamic "private_dns_zone_group" {
    for_each = length(each.value.private_dns_zone_ids) == 0 ? [] : [each.value.private_dns_zone_ids]
    content {
      name                 = each.key
      private_dns_zone_ids = private_dns_zone_group.value
    }
  }
}

resource "azurerm_management_lock" "storage" {
  count      = var.lock_enabled ? 1 : 0
  name       = "prevent-deletion"
  scope      = azurerm_storage_account.this.id
  lock_level = "CanNotDelete"
  notes      = "Protect this storage account from accidental deletion."
}

resource "azurerm_role_assignment" "storage" {
  for_each             = var.role_assignments
  scope                = azurerm_storage_account.this.id
  role_definition_name = each.value.role_definition_name
  principal_id         = each.value.principal_id
}

resource "azurerm_monitor_diagnostic_setting" "storage" {
  for_each                   = var.log_analytics_workspace_id == null ? toset([]) : toset(["blob", "file", "queue", "table"])
  name                       = "storage-${each.key}-audit"
  target_resource_id         = "${azurerm_storage_account.this.id}/${each.key}Services/default"
  log_analytics_workspace_id = var.log_analytics_workspace_id

  enabled_log {
    category = "StorageRead"
  }
  enabled_log {
    category = "StorageWrite"
  }
  enabled_log {
    category = "StorageDelete"
  }
}
