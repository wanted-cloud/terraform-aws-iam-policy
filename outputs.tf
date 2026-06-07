output "id" {
  description = "IAM policy id — for customer-managed policies this is the policy ARN. Use as the `policy_arn` input of an `aws_iam_*_policy_attachment` resource or of a future `terraform-aws-iam-role` module attachment input."
  value       = aws_iam_policy.this.id
}

output "arn" {
  description = "ARN of the IAM policy (format: `arn:aws:iam::<account-id>:policy[/<path>]<name>`). The canonical reference for attaching this policy to roles, users, and groups."
  value       = aws_iam_policy.this.arn
}

output "name" {
  description = "Resolved IAM policy name. When var.name_prefix is used, AWS appends a 28-character random suffix and the final name is only known after apply — read it from this output."
  value       = aws_iam_policy.this.name
}

output "policy" {
  description = "The policy document JSON as stored by AWS. Pass-through of var.policy, normalized by the provider (whitespace stripped, key order canonicalized)."
  value       = aws_iam_policy.this.policy
}

output "policy_id" {
  description = "IAM-internal stable policy id (format: `ANPA...`). Distinct from the ARN and from the Terraform resource id. Surfaced for audit/log correlation — most consumers should use `arn` for attachments."
  value       = aws_iam_policy.this.policy_id
}

output "attachment_count" {
  description = "Number of entities (roles, users, groups) currently attached to the policy. Computed at refresh time — zero immediately after creation. Useful for safety checks before destroying the policy."
  value       = aws_iam_policy.this.attachment_count
}

output "tags_all" {
  description = "Full tag set on the policy, including any provider-level default tags inherited from the AWS provider's `default_tags` block. Use this output (not var.tags) when asserting the effective tag state, e.g. in org-level tag-policy compliance checks."
  value       = aws_iam_policy.this.tags_all
}
