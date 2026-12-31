variable "function_app_functions" {
  description = <<EOT
Map of function_app_functions, attributes below
Required:
    - config_json
    - function_app_id
    - name
Optional:
    - enabled
    - language
    - test_data
    - file (block):
        - content (required)
        - name (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    config_json     = string
    function_app_id = string
    name            = string
    enabled         = optional(bool)
    language        = optional(string)
    test_data       = optional(string)
    file = optional(list(object({
      content = string
      name    = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.function_app_functions : (
        can(regex("^[0-9a-zA-Z](([-_0-9a-zA-Z-]{0,126})[-_0-9a-zA-Z])?$", v.name))
      )
    ])
    error_message = "must start with a letter, may only contain alphanumeric characters, dashes, underscore and up to 128 characters in length"
  }
  validation {
    condition = alltrue([
      for k, v in var.function_app_functions : (
        can(jsondecode(v.config_json))
      )
    ])
    error_message = "must be valid JSON"
  }
  validation {
    condition = alltrue([
      for k, v in var.function_app_functions : (
        v.language == null || (contains(["CSharp", "Custom", "Java", "Javascript", "Python", "PowerShell", "TypeScript"], v.language))
      )
    ])
    error_message = "must be one of: \"CSharp\", \"Custom\", \"Java\", \"Javascript\", \"Python\", \"PowerShell\", \"TypeScript\""
  }
  validation {
    condition = alltrue([
      for k, v in var.function_app_functions : (
        v.file == null || alltrue([for item in v.file : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.function_app_functions : (
        v.file == null || alltrue([for item in v.file : (length(item.content) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.function_app_functions : (
        v.test_data == null || (length(v.test_data) > 0)
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 2 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

