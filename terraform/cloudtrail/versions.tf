terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket       = "devsecops-lab-tfstate-070622743290-use1"
    key          = "cloudtrail/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-1"
}
