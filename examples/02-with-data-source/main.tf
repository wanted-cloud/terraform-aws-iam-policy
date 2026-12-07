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
