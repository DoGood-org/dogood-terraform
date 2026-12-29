terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.41"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = ">= 5.0"
    }
  }
}
