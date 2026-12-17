
terraform {
  required_version = ">= 1.10.0"

  required_providers {
    awscc = {
      source  = "hashicorp/awscc"
      version = "~> 1.86"
    }
  }

  backend "s3" {
    bucket       = "devsecops-lab-tfstate-070622743290-use1"
    key          = "guardduty/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}
