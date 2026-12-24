terraform {
  required_version = ">= 1.11" # S3 native state locking

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.59"
    }
  }

  # bucket and region come from -backend-config (see the workflow)
  backend "s3" {
    key          = "nextops/dev.tfstate"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.region
  default_tags {
    tags = { Project = "nextops", Environment = "dev", ManagedBy = "terraform" }
  }
}
