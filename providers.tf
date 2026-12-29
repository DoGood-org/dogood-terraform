terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.30"
    }
  }

  backend "s3" {
    bucket       = "dogood-infrastructure-terraform-state-69420"
    key          = "dogood-terraform/terraform.tfstate"
    region       = "us-west-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region  = var.aws_region
  profile = var.aws_profile

  default_tags {
    tags = {
      Environment = var.stage
      Project     = "dogood"
      ManagedBy   = "terraform"
    }
  }
}

# Token from cloudflare_api_token, or CLOUDFLARE_API_TOKEN when that is null
provider "cloudflare" {
  api_token = var.cloudflare_api_token
}
