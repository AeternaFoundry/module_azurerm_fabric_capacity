resource "azurerm_fabric_capacity" "fabric_capacities" {
  for_each = var.fabric_capacities

  location               = each.value.location
  name                   = each.value.name
  resource_group_name    = each.value.resource_group_name
  administration_members = each.value.administration_members
  tags                   = each.value.tags

  sku {
    name = each.value.sku.name
    tier = each.value.sku.tier
  }

  dynamic "timeouts" {
    for_each = each.value.timeouts != null ? [each.value.timeouts] : []
    content {
      create = timeouts.value.create
      delete = timeouts.value.delete
      read   = timeouts.value.read
      update = timeouts.value.update
    }
  }
}

