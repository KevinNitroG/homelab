module "nextdns" {
  source = "./modules/nextdns"

  revoke_guard_normal_domains   = var.revoke_guard_normal_domains
  revoke_guard_enhanced_domains = var.revoke_guard_enhanced_domains
}
