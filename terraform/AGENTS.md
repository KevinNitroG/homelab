# Terraform

The root configuration uses an R2 S3 backend shared by the Cloudflare module.

DNS records managed by automation, including the wildcard and ACME challenges,
and subdomains are deliberately excluded.
