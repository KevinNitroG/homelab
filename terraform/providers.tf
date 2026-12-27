terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.30"
    }
    nextdns = {
      source  = "jfgmesquita/nextdns"
      version = "0.2.0"
    }
  }
}

provider "cloudflare" {}

provider "nextdns" {}
