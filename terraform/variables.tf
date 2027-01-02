variable "cloudflare_account_id" {
  type    = string
  default = "4fea4870fb107289e4263bc6b05f7ffc"
}

variable "cloudflare_zone_id" {
  type    = string
  default = "de2d0caf29336a86fb8d44040eb734e3"
}

variable "revoke_guard_normal_domains" {
  type    = list(string)
  default = []
}

variable "revoke_guard_enhanced_domains" {
  type    = list(string)
  default = []
}
