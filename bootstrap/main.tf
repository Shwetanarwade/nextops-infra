# Run once from your machine. Creates what the pipeline itself needs before it
# can run: the remote state bucket and the IAM roles GitHub Actions assumes.

terraform {
  required_version = ">= 1.5.7"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.59"
    }
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = "nextops", ManagedBy = "terraform-bootstrap" }
  }
}

variable "region" {
  type    = string
  default = "us-east-1"
}

variable "github_repository" {
  description = "GitHub repo that will hold this code, as owner/name"
  type        = string
  validation {
    condition     = can(regex("^[A-Za-z0-9-]+/[A-Za-z0-9._-]+$", var.github_repository))
    error_message = "Use the owner/name format."
  }
}

variable "create_oidc_provider" {
  description = "Set to false if the account already has the GitHub OIDC provider"
  type        = bool
  default     = true
}

data "aws_caller_identity" "current" {}

# ---------------------------------------------------------------- State bucket

resource "aws_s3_bucket" "state" {
  bucket = "nextops-tfstate-${data.aws_caller_identity.current.account_id}-${var.region}"
  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "state" {
  bucket                  = aws_s3_bucket.state.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ---------------------------------------------------------- GitHub OIDC + roles

resource "aws_iam_openid_connect_provider" "github" {
  count          = var.create_oidc_provider ? 1 : 0
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]
}

locals {
  oidc_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
  owner    = split("/", var.github_repository)[0]
  repo     = split("/", var.github_repository)[1]

  # Repos created after 15 July 2026 put numeric IDs in the subject claim
  # (repo:owner@123/name@456:...). Older repos use repo:owner/name:...
  subject_prefixes = [
    "repo:${local.owner}/${local.repo}",
    "repo:${local.owner}@*/${local.repo}@*",
  ]
}

# Plan role: read-only, usable from pull requests and main.
data "aws_iam_policy_document" "plan_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values = flatten([for p in local.subject_prefixes : [
        "${p}:pull_request",
        "${p}:ref:refs/heads/main",
      ]])
    }
  }
}

resource "aws_iam_role" "plan" {
  name               = "nextops-infra-plan"
  assume_role_policy = data.aws_iam_policy_document.plan_trust.json
  depends_on         = [aws_iam_openid_connect_provider.github]
}

resource "aws_iam_role_policy_attachment" "plan" {
  role       = aws_iam_role.plan.name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

# Apply role: admin, usable only by a job in the "dev" environment
# running from main. Both conditions must hold.
data "aws_iam_policy_document" "apply_trust" {
  statement {
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [for p in local.subject_prefixes : "${p}:environment:dev"]
    }
    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:ref"
      values   = ["refs/heads/main"]
    }
  }
}

resource "aws_iam_role" "apply" {
  name                 = "nextops-infra-apply"
  assume_role_policy   = data.aws_iam_policy_document.apply_trust.json
  max_session_duration = 7200
  depends_on           = [aws_iam_openid_connect_provider.github]
}

resource "aws_iam_role_policy_attachment" "apply" {
  role       = aws_iam_role.apply.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# ---------------------------------------------- Values for the GitHub variables

output "AWS_REGION" { value = var.region }
output "TF_STATE_BUCKET" { value = aws_s3_bucket.state.id }
output "AWS_PLAN_ROLE_ARN" { value = aws_iam_role.plan.arn }
output "AWS_APPLY_ROLE_ARN" { value = aws_iam_role.apply.arn }
