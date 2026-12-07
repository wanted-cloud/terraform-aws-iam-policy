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
