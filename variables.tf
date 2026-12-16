variable "fabric_capacities" {
  description = <<EOT
Map of fabric_capacities, attributes below
Required:
    - location
    - name
    - resource_group_name
    - sku (block):
        - name (required)
        - tier (required)
Optional:
    - administration_members
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location               = string
    name                   = string
    resource_group_name    = string
    administration_members = optional(set(string))
    tags                   = optional(map(string))
    sku = object({
      name = string
      tier = string
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        can(regex("^[a-z]([a-z\\d]{2,62})$", v.name))
      )
    ])
    error_message = "`name` must be between 3 and 63 characters. It can contain only lowercase letters and numbers. It must start with a lowercase letter."
  }
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        contains(["F2", "F4", "F8", "F16", "F32", "F64", "F128", "F256", "F512", "F1024", "F2048"], v.sku.name)
      )
    ])
    error_message = "must be one of: \"F2\", \"F4\", \"F8\", \"F16\", \"F32\", \"F64\", \"F128\", \"F256\", \"F512\", \"F1024\", \"F2048\""
  }
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        contains(["Fabric"], v.sku.tier)
      )
    ])
    error_message = "must be one of: \"Fabric\""
  }
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        v.administration_members == null || (alltrue([for x in v.administration_members : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.fabric_capacities : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

