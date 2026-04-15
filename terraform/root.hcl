locals {
  aws_region          = "us-east-1"
  state_bucket_region = "us-east-1"
  project             = "scr"

  environment = get_env("TG_ENV", "staging")

  globals = read_terragrunt_config(find_in_parent_folders("variables_global.hcl"))

  aws_account_id = local.globals.locals.accounts[local.environment]
  eks_config     = local.globals.locals.eks[local.environment]

  bucket = "tramcase-terraform-state-${local.environment}"
}

generate "backend" {
  path      = "backend.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  backend "s3" {
    bucket       = "${local.bucket}"
    key          = "aws/${path_relative_to_include()}/${local.environment}/terraform.tfstate"
    region       = "${local.state_bucket_region}"
    encrypt      = true
    use_lockfile = true
  }
}
EOF
}

generate "providers" {
  path      = "providers.tf"
  if_exists = "overwrite_terragrunt"
  contents  = <<EOF
terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.2"
    }
  }
}

provider "aws" {
  region = "${local.aws_region}"

  default_tags {
    tags = {
      environment = "${local.environment}"
      project     = "${local.project}"
      managed-by  = "terragrunt"
      account-id  = "${local.aws_account_id}"
    }
  }

  allowed_account_ids = ["${local.aws_account_id}"]
}
EOF
}