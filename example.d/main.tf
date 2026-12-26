variable "subscription_id" {
  type        = string
  description = "Azure subscription ID."
}
variable "storage_account_name" {
  type        = string
  description = "Globally unique storage account name."
}
variable "owner" {
  type    = string
  default = "example-team"
}
variable "private_endpoints" {
  type = map(object({
    subnet_id            = string
    private_dns_zone_ids = optional(list(string), [])
  }))
  default = {}
}

resource "azurerm_resource_group" "example" {
  name     = "example-storage-rg"
  location = "westeurope"
}
module "storage" {
  source = "../"
  name   = var.storage_account_name
  resource_group = {
    name     = azurerm_resource_group.example.name
    location = azurerm_resource_group.example.location
  }
  containers        = ["example-data"]
  tags              = { owner = var.owner }
  private_endpoints = var.private_endpoints
}
