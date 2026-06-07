variable "name" {
  description = "Friendly name of the IAM policy. 1-128 characters from the IAM-allowed charset (alphanumerics + `_+=,.@-`). Mutually exclusive with var.name_prefix — exactly one of the two must be set. Changing this value forces replacement (which detaches the policy from every role/user/group)."
  type        = string
  default     = null

  validation {
    condition     = var.name == null || can(regex(local.metadata.validator_expressions["aws_iam_policy_name"], var.name == null ? "" : var.name))
    error_message = local.metadata.validator_error_messages["aws_iam_policy_name"]
  }
}

variable "name_prefix" {
  description = "Prefix used by AWS to generate a unique policy name. 1-100 characters from the IAM-allowed charset (alphanumerics + `_+=,.@-`); AWS appends a 28-character random suffix. Mutually exclusive with var.name — exactly one of the two must be set."
  type        = string
  default     = null

  validation {
    condition     = var.name_prefix == null || can(regex(local.metadata.validator_expressions["aws_iam_policy_name_prefix"], var.name_prefix == null ? "" : var.name_prefix))
    error_message = local.metadata.validator_error_messages["aws_iam_policy_name_prefix"]
  }

  # Cross-variable XOR check: exactly one of name / name_prefix must be set.
  # The condition is computed inline; the human-readable message is sourced
  # from metadata under the marker key `aws_iam_policy_name_xor`.
  validation {
    condition     = (var.name == null) != (var.name_prefix == null)
    error_message = local.metadata.validator_error_messages["aws_iam_policy_name_xor"]
  }
}

variable "path" {
  description = "IAM path prefix for the policy. Must start AND end with `/`. Defaults to the root path `/`. Useful for grouping policies under a logical namespace (e.g. `/service-role/`, `/team/platform/`). Changing this value forces replacement."
  type        = string
  default     = "/"

  validation {
    condition     = can(regex(local.metadata.validator_expressions["aws_iam_policy_path"], var.path))
    error_message = local.metadata.validator_error_messages["aws_iam_policy_path"]
  }
}

variable "description" {
  description = "Human-readable description of the policy. 1000 characters or fewer. Set once at creation — AWS does not support updating the description of a managed policy in place (the provider will force replacement)."
  type        = string
  default     = null

  validation {
    condition     = var.description == null || length(var.description == null ? "" : var.description) <= tonumber(local.metadata.validator_expressions["aws_iam_policy_description"])
    error_message = local.metadata.validator_error_messages["aws_iam_policy_description"]
  }
}

variable "policy" {
  description = "IAM policy document as a JSON string. Typically produced via `jsonencode({...})` or the `aws_iam_policy_document` data source. Must be valid JSON and must not exceed 6144 characters after whitespace removal (AWS hard limit on managed policies). Document versioning is managed by AWS — updates create a new default version and prune the oldest when the per-policy 5-version limit is hit."
  type        = string

  validation {
    condition     = can(jsondecode(var.policy))
    error_message = local.metadata.validator_error_messages["aws_iam_policy_document_json"]
  }

  validation {
    condition     = length(replace(var.policy, "/\\s/", "")) <= tonumber(local.metadata.validator_expressions["aws_iam_policy_document_size"])
    error_message = local.metadata.validator_error_messages["aws_iam_policy_document_size"]
  }
}

variable "tags" {
  description = "Tags applied to the IAM policy. Merged with module-level wanted-cloud:* tags (lower precedence) — caller tags win on key conflict."
  type        = map(string)
  default     = {}
}
