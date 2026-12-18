terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    bucket = "homelab-state"
    key    = "homelab/terraform.tfstate"
    region = "auto"
    endpoints = {
      s3 = "https://4fea4870fb107289e4263bc6b05f7ffc.r2.cloudflarestorage.com"
    }
    skip_credentials_validation = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_requesting_account_id  = true
    skip_s3_checksum            = true
    use_path_style              = true
  }
}
