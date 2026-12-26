variable "name" {
  type        = string
  description = "Globally unique storage account name."
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Use 3 to 24 lowercase letters and digits."
  }
}

variable "resource_group" {
  type = object({
    name     = string
    location = string
    tags     = optional(map(string), {})
  })
  description = "Resource group containing the storage account."
}

variable "replication_type" {
  type        = string
  description = "Storage redundancy configuration."
  default     = "LRS"
  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.replication_type)
    error_message = "Select a supported standard storage replication type."
  }
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Enable public endpoints subject to network rules."
  default     = false
}

variable "shared_access_key_enabled" {
  type        = bool
  description = "Allow shared key authentication for workloads that require it."
  default     = false
}

variable "network_rules" {
  type = object({
    bypass                     = optional(set(string), ["None"])
    ip_rules                   = optional(set(string), [])
    virtual_network_subnet_ids = optional(set(string), [])
  })
  description = "Explicitly allowed IPs and service-endpoint subnets. The default action is Deny."
  default     = {}
}

variable "retention_days" {
  type        = number
  description = "Soft-delete retention for blobs and containers."
  default     = 14
  validation {
    condition     = var.retention_days >= 1 && var.retention_days <= 365 && floor(var.retention_days) == var.retention_days
    error_message = "Retention must be a whole number from 1 to 365 days."
  }
}

variable "containers" {
  type        = set(string)
  description = "Names of private blob containers."
  default     = []
}

variable "file_shares" {
  type        = map(number)
  description = "Azure Files share names mapped to their quota in GiB."
  default     = {}
}

variable "private_endpoints" {
  type = map(object({
    subnet_id            = string
    location             = optional(string)
    private_dns_zone_ids = optional(list(string), [])
  }))
  description = "Optional endpoint configurations keyed by Azure Storage subresource (blob, file, queue, table, dfs, or web)."
  default     = {}
  validation {
    condition     = alltrue([for name in keys(var.private_endpoints) : contains(["blob", "file", "queue", "table", "dfs", "web"], name)])
    error_message = "Private endpoint keys must be valid storage subresources."
  }
}

variable "system_assigned_identity_enabled" {
  type        = bool
  description = "Enable a system-assigned managed identity."
  default     = false
}

variable "lock_enabled" {
  type        = bool
  description = "Protect the account with a CanNotDelete management lock."
  default     = false
}

variable "role_assignments" {
  type = map(object({
    principal_id         = string
    role_definition_name = string
  }))
  description = "Explicit Azure RBAC grants keyed by stable caller-defined names."
  default     = {}
}

variable "tags" {
  type        = map(string)
  description = "Additional resource tags."
  default     = {}
}

variable "log_analytics_workspace_id" {
  type        = string
  description = "Optional Log Analytics workspace for read, write and delete audit logs across storage services."
  default     = null
}
