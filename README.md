<!-- BEGIN_TF_DOCS -->
# wanted-cloud/terraform-aws-iam-policy

Terraform building block managing a single customer-managed AWS IAM policy.

## Table of contents

- [Requirements](#requirements)
- [Providers](#providers)
- [Variables](#inputs)
- [Outputs](#outputs)
- [Resources](#resources)
- [Usage](#usage)
- [Importing existing resources](#importing-existing-resources)
- [Gotchas](#gotchas)
- [Contributing](#contributing)

## Requirements

The following requirements are needed by this module:

- <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) (>= 1.9)

- <a name="requirement_aws"></a> [aws](#requirement\_aws) (5.100.0)

## Providers

The following providers are used by this module:

- <a name="provider_aws"></a> [aws](#provider\_aws) (5.100.0)

## Required Inputs

The following input variables are required:

### <a name="input_policy"></a> [policy](#input\_policy)

Description: IAM policy document as a JSON string. Typically produced via `jsonencode({...})` or the `aws_iam_policy_document` data source. Must be valid JSON and must not exceed 6144 characters after whitespace removal (AWS hard limit on managed policies). Document versioning is managed by AWS — updates create a new default version and prune the oldest when the per-policy 5-version limit is hit.

Type: `string`

## Optional Inputs

The following input variables are optional (have default values):

### <a name="input_description"></a> [description](#input\_description)

Description: Human-readable description of the policy. 1000 characters or fewer. Set once at creation — AWS does not support updating the description of a managed policy in place (the provider will force replacement).

Type: `string`

Default: `null`

### <a name="input_metadata"></a> [metadata](#input\_metadata)

Description: Metadata definitions for the module, this is optional construct allowing override of the module defaults defintions of validation expressions, error messages, resource timeouts and default tags.

Type:

```hcl
object({
    resource_timeouts = optional(
      map(
        object({
          create = optional(string, "30m")
          read   = optional(string, "5m")
          update = optional(string, "30m")
          delete = optional(string, "30m")
        })
      ), {}
    )
    tags                     = optional(map(string), {})
    validator_error_messages = optional(map(string), {})
    validator_expressions    = optional(map(string), {})
  })
```

Default: `{}`

### <a name="input_name"></a> [name](#input\_name)

Description: Friendly name of the IAM policy. 1-128 characters from the IAM-allowed charset (alphanumerics + `_+=,.@-`). Mutually exclusive with var.name\_prefix — exactly one of the two must be set. Changing this value forces replacement (which detaches the policy from every role/user/group).

Type: `string`

Default: `null`

### <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix)

Description: Prefix used by AWS to generate a unique policy name. 1-100 characters from the IAM-allowed charset (alphanumerics + `_+=,.@-`); AWS appends a 28-character random suffix. Mutually exclusive with var.name — exactly one of the two must be set.

Type: `string`

Default: `null`

### <a name="input_path"></a> [path](#input\_path)

Description: IAM path prefix for the policy. Must start AND end with `/`. Defaults to the root path `/`. Useful for grouping policies under a logical namespace (e.g. `/service-role/`, `/team/platform/`). Changing this value forces replacement.

Type: `string`

Default: `"/"`

### <a name="input_tags"></a> [tags](#input\_tags)

Description: Tags applied to the IAM policy. Merged with module-level wanted-cloud:* tags (lower precedence) — caller tags win on key conflict.

Type: `map(string)`

Default: `{}`

## Outputs

The following outputs are exported:

### <a name="output_arn"></a> [arn](#output\_arn)

Description: ARN of the IAM policy (format: `arn:aws:iam::<account-id>:policy[/<path>]<name>`). The canonical reference for attaching this policy to roles, users, and groups.

### <a name="output_attachment_count"></a> [attachment\_count](#output\_attachment\_count)

Description: Number of entities (roles, users, groups) currently attached to the policy. Computed at refresh time — zero immediately after creation. Useful for safety checks before destroying the policy.

### <a name="output_id"></a> [id](#output\_id)

Description: IAM policy id — for customer-managed policies this is the policy ARN. Use as the `policy_arn` input of an `aws_iam_*_policy_attachment` resource or of a future `terraform-aws-iam-role` module attachment input.

### <a name="output_name"></a> [name](#output\_name)

Description: Resolved IAM policy name. When var.name\_prefix is used, AWS appends a 28-character random suffix and the final name is only known after apply — read it from this output.

### <a name="output_policy"></a> [policy](#output\_policy)

Description: The policy document JSON as stored by AWS. Pass-through of var.policy, normalized by the provider (whitespace stripped, key order canonicalized).

### <a name="output_policy_id"></a> [policy\_id](#output\_policy\_id)

Description: IAM-internal stable policy id (format: `ANPA...`). Distinct from the ARN and from the Terraform resource id. Surfaced for audit/log correlation — most consumers should use `arn` for attachments.

### <a name="output_tags_all"></a> [tags\_all](#output\_tags\_all)

Description: Full tag set on the policy, including any provider-level default tags inherited from the AWS provider's `default_tags` block. Use this output (not var.tags) when asserting the effective tag state, e.g. in org-level tag-policy compliance checks.

## Resources

The following resources are used by this module:

- [aws_iam_policy.this](https://registry.terraform.io/providers/hashicorp/aws/5.100.0/docs/resources/iam_policy) (resource)

## Usage

> For more detailed examples navigate to `examples` folder of this repository.

Module was also published via Terraform Registry and can be used as a module from the registry.

```hcl
module "policy" {
  source  = "wanted-cloud/iam-policy/aws"
  version = "~> 0.1"

  name = "ReadOnlyS3Example"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:Get*", "s3:List*"]
      Resource = "*"
    }]
  })
}
```

This module is intentionally a **single-resource building block** — one IAM
policy per module instance. The N-to-1 mapping (declaring many policies)
lives at the root / composition layer: callers `for_each` the module or
stamp explicit named instances and pass the resulting `arn` outputs into
role/user/group attachments. The building block stays pure, so dependency
inversion is preserved.

This module covers **IAM identity policies only** — customer-managed
policies attached to roles, users, and groups. For AWS Organizations
Service Control Policies (SCPs), Tag Policies, and the other Organizations
policy types, use [`terraform-aws-organization-policy`](https://github.com/wanted-cloud/terraform-aws-organization-policy)
(T1.03). Attachments are intentionally out of scope of this module — wire
the policy ARN into `aws_iam_role_policy_attachment`, `aws_iam_user_policy_attachment`,
`aws_iam_group_policy_attachment`, or a future `terraform-aws-iam-role`
module at the composition layer.

### Minimal — a single inline-jsonencode policy

```hcl
terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
  }
}

# Minimal example: a single customer-managed IAM policy granting read-only
# access to all S3 buckets in the account. The policy document is built with
# jsonencode() to keep it whitespace-compact (the AWS 6144-char limit is
# measured after whitespace removal, but jsonencode also avoids accidental
# heredoc indentation surprises).
module "policy" {
  source = "../.."

  name        = "ReadOnlyS3Example"
  description = "Read-only access to all S3 buckets in the account."

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadOnlyS3"
        Effect = "Allow"
        Action = [
          "s3:Get*",
          "s3:List*",
        ]
        Resource = "*"
      },
    ]
  })

  tags = {
    Environment = "shared"
    Owner       = "platform-team"
  }
}
```

### With data source — policy built via aws_iam_policy_document

```hcl
terraform {
  required_version = ">= 1.9"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "5.100.0"
    }
  }
}

# Realistic example: allow a Lambda function to read objects from a single
# named S3 bucket. The policy document is authored with the
# `aws_iam_policy_document` data source — the canonical wanted-cloud
# composition pattern (data source for HCL-native policy authoring + module
# for the resource lifecycle). The `.json` attribute of the data source is
# the JSON string that gets passed straight into var.policy.
data "aws_iam_policy_document" "lambda_s3_read" {
  statement {
    sid    = "ReadBucketContents"
    effect = "Allow"

    actions = [
      "s3:GetObject",
      "s3:ListBucket",
    ]

    resources = [
      "arn:aws:s3:::example-lambda-input-bucket",
      "arn:aws:s3:::example-lambda-input-bucket/*",
    ]
  }
}

module "policy" {
  source = "../.."

  name        = "LambdaS3ReadExample"
  path        = "/service-role/"
  description = "Allows Lambda functions to read objects from the example-lambda-input-bucket S3 bucket."

  policy = data.aws_iam_policy_document.lambda_s3_read.json

  tags = {
    Environment = "shared"
    Owner       = "platform-team"
    Service     = "lambda"
  }
}
```

## Importing existing resources

When an IAM policy already exists in the account (it predates Terraform
management, or was created via the console / a different tool), import it
before the first `terraform apply`:

```bash
terraform import 'module.policy.aws_iam_policy.this' arn:aws:iam::123456789012:policy/ExamplePolicy
```

The policy ARN is the import key. After import, run `terraform plan` and
reconcile any drift on `name`, `path`, `description`, `policy`, and `tags`.
Note that `description` drift will force replacement (AWS does not support
updating it in place) — match the existing value verbatim in HCL.

## Gotchas

Read these before applying in any account that matters.

| # | Gotcha | Mitigation |
|---|---|---|
| 1 | **6144-character hard limit on the policy document** — AWS measures the size after whitespace removal. Hand-formatted JSON or unindented heredocs can falsely report under-limit at plan and then fail at apply on a borderline document. | Build documents with `jsonencode({...})` or the `aws_iam_policy_document` data source — both emit whitespace-compact output. The module pre-validates document size at plan time using the same whitespace-removed measurement AWS uses. |
| 2 | **`name` and `name_prefix` are mutually exclusive** — exactly one must be set. The module enforces this with a cross-variable validator at plan time so the error surfaces before `terraform apply` instead of as an AWS API rejection. | Pick `name` for stable, human-readable policy names; pick `name_prefix` when the policy is one of N parallel instances that need a guaranteed-unique name (the `for_each` composition pattern). Never set both. |
| 3 | **`path` must start AND end with `/`** — `"my-policies"` is invalid, `"/my-policies/"` is correct. Default is the root path `/`. | Treat path as a namespace prefix, not a name component. Common conventions: `/service-role/` for policies attached to service roles, `/team/<team>/` for team-owned policies. |
| 4 | **Attachments are out of scope** — this module only creates the policy artifact. Roles, users, and groups are attached via `aws_iam_role_policy_attachment`, `aws_iam_user_policy_attachment`, `aws_iam_group_policy_attachment`, or a future `terraform-aws-iam-role` module that consumes this module's `arn` output. | Wire the `module.policy.arn` output into your attachment resources at the composition layer. The single-resource building-block shape keeps dependency inversion clean. |
| 5 | **Renaming the policy forces replacement** — `name` is a ForceNew field. Replacement destroys the old policy (which AWS does *not* allow if it is still attached anywhere — `DeleteConflict`), then creates the new one. Any out-of-band attachments are silently lost. | Treat `name` as immutable in practice. If you must rename, plan to manually detach the policy from every consumer, apply the rename, then re-attach. The `attachment_count` output is a useful pre-flight check. |
| 6 | **IAM is eventually consistent** — a newly-created policy can briefly fail to attach with `NoSuchEntity` for a few seconds after creation. Inside a single `terraform apply` the dependency graph (attachment depends on policy) usually masks this, but cross-stack consumers may hit it on a fresh ARN. | Rely on Terraform's implicit dependency ordering when policy + attachment live in the same plan. For cross-stack references, prefer reading the ARN via a data source rather than a hardcoded string — the data source enforces existence at refresh time. |
| 7 | **`tags_all` includes provider-inherited tags** — when the AWS provider has a `default_tags` block, those tags are merged in at apply time and appear in `tags_all` but not `tags`. | Use the `tags_all` output (not `tags`) when asserting effective tag state, e.g. in org-level tag-policy compliance checks. The plain `tags` attribute reflects only module-scoped tags. |
| 8 | **For SCPs use `terraform-aws-organization-policy`** — this module is for IAM identity policies (attached to principals inside a single account). Service Control Policies, Tag Policies, Backup Policies, and the other AWS Organizations policy types are a different resource (`aws_organizations_policy`) with different size limits, charsets, and attachment semantics. | Use [`terraform-aws-organization-policy`](https://github.com/wanted-cloud/terraform-aws-organization-policy) (T1.03) for Organizations-level policies. Do not try to reuse this module for SCPs — the resource types are not interchangeable. |
| 9 | **AWS retains the last 5 policy versions** — every `var.policy` change creates a new default version. After 5 versions, the oldest is pruned. The provider handles this transparently for managed policies, but if you have external tooling holding a version-id reference, that reference can disappear. | If you need long-term version history beyond 5 entries, snapshot policy bodies in source control (which you already do by storing them in HCL). Do not depend on AWS-side version retention. |

## Contributing

_Contributions are welcomed and must follow [Code of Conduct](https://github.com/wanted-cloud/.github?tab=coc-ov-file) and common [Contributions guidelines](https://github.com/wanted-cloud/.github/blob/main/docs/CONTRIBUTING.md)._

> If you'd like to report security issue please follow [security guidelines](https://github.com/wanted-cloud/.github?tab=security-ov-file).
---
<sup><sub>_2025 &copy; All rights reserved - WANTED.solutions s.r.o._</sub></sup>
<!-- END_TF_DOCS -->
