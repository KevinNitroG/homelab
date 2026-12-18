terraform {
  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.30"
    }
    nextdns = {
      source  = "jfgmesquita/nextdns"
      version = "0.1.1"
    }
  }
}

provider "cloudflare" {}

provider "nextdns" {}
