locals {
  // Here you can define module metadata
  definitions = {
    tags = {
      ManagedBy             = "Terraform"
      "wanted-cloud:module" = "terraform-aws-iam-policy"
      "wanted-cloud:tier"   = "T2.01"
    }
    validator_expressions = {
      // AWS IAM Policy resource
      // IAM names: 1-128 chars, charset per AWS docs is [\w+=,.@-] (alphanumerics,
      // underscore, plus, equals, comma, period, at, hyphen).
      aws_iam_policy_name = "^[\\w+=,.@-]{1,128}$"
      // IAM name_prefix: same charset, capped at 100 chars (AWS reserves 28
      // chars for the random suffix to keep the final name <= 128).
      aws_iam_policy_name_prefix = "^[\\w+=,.@-]{1,100}$"
      // IAM path must start AND end with `/` and contain only IAM-safe chars
      // between segments. Default root path is "/".
      aws_iam_policy_path = "^/([\\w+=,.@-]+/)*$"
      // IAM policy description length limit (chars).
      aws_iam_policy_description = "1000"
      // AWS hard limit on managed policy document size (chars, whitespace-removed).
      aws_iam_policy_document_size = "6144"
      // Marker-only entry: the XOR(name, name_prefix) check is computed in the
      // variable validator condition directly; this key exists so the
      // error_message can be sourced from metadata like every other validator.
      aws_iam_policy_name_xor = "xor"
      // Marker-only entry: JSON validity is checked via can(jsondecode(...)).
      aws_iam_policy_document_json = "can-jsondecode"
    }
    validator_error_messages = {
      // AWS IAM Policy resource
      aws_iam_policy_name          = "name must be 1-128 characters and contain only the IAM-allowed character set (alphanumerics + `_+=,.@-`)."
      aws_iam_policy_name_prefix   = "name_prefix must be 1-100 characters and contain only the IAM-allowed character set (alphanumerics + `_+=,.@-`). AWS appends a 28-character random suffix, so the prefix is capped 28 chars short of the 128-char name ceiling."
      aws_iam_policy_path          = "path must start AND end with '/' and contain only the IAM-allowed character set (alphanumerics + `_+=,.@-`) between segments. Example: '/', '/service-role/', '/team/platform/'."
      aws_iam_policy_description   = "description must be 1000 characters or fewer."
      aws_iam_policy_document_size = "policy document must be 6144 characters or fewer after whitespace removal (AWS hard limit on managed policies). Use jsonencode(...) to keep documents compact."
      aws_iam_policy_name_xor      = "Exactly one of var.name or var.name_prefix must be set (they are mutually exclusive)."
      aws_iam_policy_document_json = "policy must be a valid JSON string. Use jsonencode(...) or the aws_iam_policy_document data source to build it."
    }
  }
}
