# Azure Storage account

This Terraform and OpenTofu module creates standard general-purpose v2 storage accounts with HTTPS, TLS 1.2 and infrastructure encryption, private containers, blob versioning and soft deletion. Shared keys and public network access are disabled by default. Optional file shares, managed identity, deletion lock, RBAC, Log Analytics diagnostics and private endpoints use standard AzureRM resources. Existing private DNS zones are supplied by the caller.

## Usage

See [example.d](example.d/) for a deployable root. Set the subscription and globally unique account name. Provide an endpoint subnet and zone IDs for private connectivity. Configure Azure Files authentication in your environment as needed. The module exposes resource IDs and endpoints without access keys or connection strings.

This module uses a new interface and standard storage account type. Review state addresses and caller migration before adopting the new source.

## Storage policy

The account defaults to private networking with no trusted-service bypass. Enable bypass only for a service that requires it. Supply `log_analytics_workspace_id` for Azure Monitor read, write and delete logs on blob, file, queue and table services.

The default LRS deployment keeps replicas in one region. Select GRS or GZRS where regional recovery is required. The account uses Microsoft-managed keys and infrastructure encryption. Deployments requiring customer-managed keys need a separate key configuration.

The four resource-specific Trivy exceptions in `main.tf` cover these decisions. Review them by 2027-03-31.

## Verification

Run `scripts/verify.sh` with the tools in `.tool-versions`. Terraform and OpenTofu mocks cover secure defaults, containers, file shares, private endpoints, locks and roles. `scripts/verify-emulator.sh` exercises the supported management-plane storage lifecycle. Actual data-plane authorization and private connectivity require Azure. LRS is the low-cost default; redundancy, diagnostic destination and customer-managed keys need review against the deployment requirements.

## License

[Apache-2.0](LICENSE) · [Source and releases](https://github.com/vhco-pro/terraform-azurerm-storage-account)

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 5.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | ~> 5.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_management_lock.storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/management_lock) | resource |
| [azurerm_monitor_diagnostic_setting.storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/monitor_diagnostic_setting) | resource |
| [azurerm_private_endpoint.storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/private_endpoint) | resource |
| [azurerm_role_assignment.storage](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/role_assignment) | resource |
| [azurerm_storage_account.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [azurerm_storage_container.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |
| [azurerm_storage_share.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_share) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_containers"></a> [containers](#input\_containers) | Names of private blob containers. | `set(string)` | `[]` | no |
| <a name="input_file_shares"></a> [file\_shares](#input\_file\_shares) | Azure Files share names mapped to their quota in GiB. | `map(number)` | `{}` | no |
| <a name="input_lock_enabled"></a> [lock\_enabled](#input\_lock\_enabled) | Protect the account with a CanNotDelete management lock. | `bool` | `false` | no |
| <a name="input_log_analytics_workspace_id"></a> [log\_analytics\_workspace\_id](#input\_log\_analytics\_workspace\_id) | Optional Log Analytics workspace for read, write and delete audit logs across storage services. | `string` | `null` | no |
| <a name="input_name"></a> [name](#input\_name) | Globally unique storage account name. | `string` | n/a | yes |
| <a name="input_network_rules"></a> [network\_rules](#input\_network\_rules) | Explicitly allowed IPs and service-endpoint subnets. The default action is Deny. | <pre>object({<br/>    bypass                     = optional(set(string), ["None"])<br/>    ip_rules                   = optional(set(string), [])<br/>    virtual_network_subnet_ids = optional(set(string), [])<br/>  })</pre> | `{}` | no |
| <a name="input_private_endpoints"></a> [private\_endpoints](#input\_private\_endpoints) | Optional endpoint configurations keyed by Azure Storage subresource (blob, file, queue, table, dfs, or web). | <pre>map(object({<br/>    subnet_id            = string<br/>    location             = optional(string)<br/>    private_dns_zone_ids = optional(list(string), [])<br/>  }))</pre> | `{}` | no |
| <a name="input_public_network_access_enabled"></a> [public\_network\_access\_enabled](#input\_public\_network\_access\_enabled) | Enable public endpoints subject to network rules. | `bool` | `false` | no |
| <a name="input_replication_type"></a> [replication\_type](#input\_replication\_type) | Storage redundancy configuration. | `string` | `"LRS"` | no |
| <a name="input_resource_group"></a> [resource\_group](#input\_resource\_group) | Resource group containing the storage account. | <pre>object({<br/>    name     = string<br/>    location = string<br/>    tags     = optional(map(string), {})<br/>  })</pre> | n/a | yes |
| <a name="input_retention_days"></a> [retention\_days](#input\_retention\_days) | Soft-delete retention for blobs and containers. | `number` | `14` | no |
| <a name="input_role_assignments"></a> [role\_assignments](#input\_role\_assignments) | Explicit Azure RBAC grants keyed by stable caller-defined names. | <pre>map(object({<br/>    principal_id         = string<br/>    role_definition_name = string<br/>  }))</pre> | `{}` | no |
| <a name="input_shared_access_key_enabled"></a> [shared\_access\_key\_enabled](#input\_shared\_access\_key\_enabled) | Allow shared key authentication for workloads that require it. | `bool` | `false` | no |
| <a name="input_system_assigned_identity_enabled"></a> [system\_assigned\_identity\_enabled](#input\_system\_assigned\_identity\_enabled) | Enable a system-assigned managed identity. | `bool` | `false` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Additional resource tags. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_container_ids"></a> [container\_ids](#output\_container\_ids) | Private container IDs. |
| <a name="output_file_share_ids"></a> [file\_share\_ids](#output\_file\_share\_ids) | File share IDs. |
| <a name="output_primary_blob_endpoint"></a> [primary\_blob\_endpoint](#output\_primary\_blob\_endpoint) | Blob service endpoint. |
| <a name="output_private_endpoint_ids"></a> [private\_endpoint\_ids](#output\_private\_endpoint\_ids) | Private endpoint IDs keyed by storage subresource. |
| <a name="output_storage_account_id"></a> [storage\_account\_id](#output\_storage\_account\_id) | Storage account ARM ID. |
| <a name="output_storage_account_name"></a> [storage\_account\_name](#output\_storage\_account\_name) | Storage account name. |
<!-- END_TF_DOCS -->
