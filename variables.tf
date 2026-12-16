variable "static_web_apps" {
  description = <<EOT
Map of static_web_apps, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - app_settings
    - configuration_file_changes_enabled
    - preview_environments_enabled
    - public_network_access_enabled
    - repository_branch
    - repository_token
    - repository_token_key_vault_id (with repository_token_key_vault_secret_name, reads repository_token from Key Vault instead)
    - repository_token_key_vault_secret_name (with repository_token_key_vault_id, reads repository_token from Key Vault instead)
    - repository_url
    - sku_size
    - sku_tier
    - tags
    - basic_auth (block):
        - environments (required)
        - password (required)
    - identity (block):
        - identity_ids (optional)
        - type (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location                               = string
    name                                   = string
    resource_group_name                    = string
    app_settings                           = optional(map(string))
    configuration_file_changes_enabled     = optional(bool)
    preview_environments_enabled           = optional(bool)
    public_network_access_enabled          = optional(bool)
    repository_branch                      = optional(string)
    repository_token                       = optional(string)
    repository_token_key_vault_id          = optional(string)
    repository_token_key_vault_secret_name = optional(string)
    repository_url                         = optional(string)
    sku_size                               = optional(string)
    sku_tier                               = optional(string)
    tags                                   = optional(map(string))
    basic_auth = optional(object({
      environments = string
      password     = string
    }))
    identity = optional(object({
      identity_ids = optional(set(string))
      type         = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        (v.repository_token_key_vault_id == null) == (v.repository_token_key_vault_secret_name == null)
      )
    ])
    error_message = "must set both repository_token_key_vault_id and repository_token_key_vault_secret_name, or neither"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        can(regex("^[0-9a-zA-Z-]{1,60}$", v.name))
      )
    ])
    error_message = "[from validate.StaticWebAppName: must match ^[0-9a-zA-Z-]{1,60}$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        v.sku_tier == null || (contains(["Standard", "Free"], v.sku_tier))
      )
    ])
    error_message = "must be one of: \"Standard\", \"Free\""
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        v.sku_size == null || (contains(["Standard", "Free"], v.sku_size))
      )
    ])
    error_message = "must be one of: \"Standard\", \"Free\""
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        v.basic_auth == null || (contains(["AllEnvironments", "StagingEnvironments"], v.basic_auth.environments))
      )
    ])
    error_message = "must be one of: \"AllEnvironments\", \"StagingEnvironments\""
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        v.identity == null || (contains(["UserAssigned", "SystemAssigned"], v.identity.type))
      )
    ])
    error_message = "must be one of: \"UserAssigned\", \"SystemAssigned\""
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        v.identity == null || (v.identity.identity_ids == null || (alltrue([for x in v.identity.identity_ids : can(regex("^(/[^/]+/[^/]+)+$", x))])))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        v.repository_token == null || (length(v.repository_token) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        v.repository_branch == null || (length(v.repository_branch) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.static_web_apps : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 6 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

