/*
 * # wanted-cloud/terraform-aws-iam-policy
 *
 * Terraform building block managing a single customer-managed AWS IAM policy.
 */

resource "aws_iam_policy" "this" {
  name        = var.name
  name_prefix = var.name_prefix
  path        = var.path
  description = var.description
  policy      = var.policy

  tags = merge(local.metadata.tags, var.tags)

  # NOTE: `aws_iam_policy` does not expose a `timeouts {}` block in the AWS
  # provider schema (v5.x) — verified via `terraform providers schema -json`.
  # Resource-type-keyed timeout overrides remain surfaced through
  # var.metadata.resource_timeouts for cross-module consistency but cannot be
  # wired on this resource.
}
