resource "nextdns_profile" "revoke_guard_normal" {
  name = "Revoke Guard Normal"
  lifecycle {
    prevent_destroy = true
  }
}

resource "nextdns_denylist" "revoke_guard_normal" {
  profile_id = nextdns_profile.revoke_guard_normal.id
  dynamic "domain" {
    for_each = { for domain in var.revoke_guard_normal_domains : domain => true }
    content {
      id     = domain.key
      active = domain.value
    }
  }
}
