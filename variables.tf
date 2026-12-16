variable "api_management_workspace_named_values" {
  description = <<EOT
Map of api_management_workspace_named_values, attributes below
Required:
    - api_management_workspace_id
    - display_name
    - name
Optional:
    - secret
    - tags
    - value
    - value_key_vault_id (with value_key_vault_secret_name, reads value from Key Vault instead)
    - value_key_vault_secret_name (with value_key_vault_id, reads value from Key Vault instead)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
    - value_from_key_vault (block):
        - identity_client_id (optional)
        - secret_id (required)
EOT

  type = map(object({
    api_management_workspace_id = string
    display_name                = string
    name                        = string
    secret                      = optional(bool)
    tags                        = optional(list(string))
    value                       = optional(string)
    value_key_vault_id          = optional(string)
    value_key_vault_secret_name = optional(string)
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
    value_from_key_vault = optional(object({
      identity_client_id = optional(string)
      secret_id          = string
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.api_management_workspace_named_values : (
        (v.value_key_vault_id == null) == (v.value_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both value_key_vault_id and value_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_workspace_named_values : (
        can(regex("^[a-zA-Z](?:[a-zA-Z0-9-]{0,254}[a-zA-Z0-9])?$", v.name))
      )
    ])
    error_message = "`name` must be 1-256 characters, starting with a letter, and using only letters, numbers, or hyphens"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_workspace_named_values : (
        can(regex("^[A-Za-z0-9-._]{1,256}$", v.display_name))
      )
    ])
    error_message = "`display_name` must be 1-256 characters and can only contain letters, numbers, hyphens, periods, and underscores"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_workspace_named_values : (
        v.value == null || (length(v.value) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.api_management_workspace_named_values : (
        v.value_from_key_vault == null || (v.value_from_key_vault.identity_client_id == null || (can(regex("^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$", v.value_from_key_vault.identity_client_id))))
      )
    ])
    error_message = "must be a valid UUID"
  }
  # Note: 4 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

