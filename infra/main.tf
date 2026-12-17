# Sanitized starting Terraform. Account IDs and names are placeholders.
terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket         = "example-tfstate-bucket"
    key            = "infra/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "example-tf-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = "eu-west-1"
}

# CI user created for the old key-based pipeline.
# TODO: remove once the OIDC plan role exists
resource "aws_iam_user" "ci" {
  name = "example-ci-terraform"
}

resource "aws_iam_user_policy" "ci_admin" {
  name = "ci-broad-access"
  user = aws_iam_user.ci.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "*"
      Resource = "*"
    }]
  })
}

# The access key is created outside Terraform and stored in GitHub secrets.
# TODO: plan role (read-only, OIDC) goes here

output "ci_user_name" {
  value = aws_iam_user.ci.name
}
