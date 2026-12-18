output "nextdns_profiles" {
  description = "NextDNS profile IDs and connection endpoints."
  value       = module.nextdns.profiles
}

output "nextdns_setup_guide" {
  description = "NextDNS connection settings for each profile."
  value = join("\n\n", [
    for name, profile in module.nextdns.profiles : <<-EOT
      ${upper(name)}
      ID: ${profile.id}
      DNS-over-TLS/QUIC: ${profile.dns_over_tls_quic}
      DNS-over-HTTPS: ${profile.dns_over_https}
      IPv6: ${join(", ", profile.ipv6)}
      Dedicated IPv4: ${join(", ", profile.ipv4)}
      Linked-IP IPv4: ${join(", ", profile.linked_ip_servers)}
    EOT
  ])
}
