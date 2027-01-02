output "nextdns_profiles" {
  description = "NextDNS profile IDs and connection endpoints."
  value       = module.nextdns.profiles
  sensitive   = true
}

output "nextdns_home_linked_ip_url" {
  description = "Private URL for updating the home profile's linked IP."
  value       = module.nextdns.home_linked_ip_url
  sensitive   = true
}
