resource "cloudflare_dns_record" "records" {
  for_each = var.dns_records

  zone_id = var.zone_id
  name    = "kevinnitro.id.vn"
  type    = each.value.type
  content = each.value.content
  ttl     = each.value.ttl
  comment = each.value.comment
  proxied = false
}

resource "cloudflare_r2_bucket" "cnpg" {
  account_id = var.account_id
  name       = "homelab-cnpg-cluster"

  lifecycle {
    prevent_destroy = true
  }
}

resource "cloudflare_r2_bucket" "state" {
  account_id = var.account_id
  name       = "homelab-state"

  lifecycle {
    prevent_destroy = true
  }
}
