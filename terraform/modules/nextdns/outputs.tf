data "nextdns_setup" "public" {
  profile_id = nextdns_profile.public.id
}

data "nextdns_setup" "home" {
  profile_id = nextdns_profile.home.id
}

data "nextdns_setup" "revoke_guard_normal" {
  profile_id = nextdns_profile.revoke_guard_normal.id
}

output "home_linked_ip_url" {
  value     = "https://link-ip.nextdns.io/${nextdns_profile.home.id}/${data.nextdns_setup.home.linked_ip_update_token}"
  sensitive = true
}

output "profiles" {
  sensitive = true
  value = {
    public = {
      id                = nextdns_profile.public.id
      dns_over_tls_quic = data.nextdns_setup.public.dot_hostname
      dns_over_https    = data.nextdns_setup.public.doh_url
      ipv6              = data.nextdns_setup.public.ipv6
      ipv4              = data.nextdns_setup.public.ipv4
      linked_ip_servers = data.nextdns_setup.public.linked_ip_servers
    }
    home = {
      id                = nextdns_profile.home.id
      dns_over_tls_quic = data.nextdns_setup.home.dot_hostname
      dns_over_https    = data.nextdns_setup.home.doh_url
      ipv6              = data.nextdns_setup.home.ipv6
      ipv4              = data.nextdns_setup.home.ipv4
      linked_ip_servers = data.nextdns_setup.home.linked_ip_servers
    }
    revoke_guard_normal = {
      id                = nextdns_profile.revoke_guard_normal.id
      dns_over_tls_quic = data.nextdns_setup.revoke_guard_normal.dot_hostname
      dns_over_https    = data.nextdns_setup.revoke_guard_normal.doh_url
      ipv6              = data.nextdns_setup.revoke_guard_normal.ipv6
      ipv4              = data.nextdns_setup.revoke_guard_normal.ipv4
      linked_ip_servers = data.nextdns_setup.revoke_guard_normal.linked_ip_servers
    }
  }
}
