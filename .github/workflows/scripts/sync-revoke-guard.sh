#!/usr/bin/env bash
set -euo pipefail

normal_url="https://raw.githubusercontent.com/RzMY/IOS-AntiRevoke-DNS-Rules/main/output/domains.txt"
enhanced_url="https://raw.githubusercontent.com/RzMY/IOS-AntiRevoke-DNS-Rules/main/output/enhanced/enhanced-domains.txt"
out="${1:-terraform/revoke-guard.auto.tfvars.json}"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

curl -fsSL "$normal_url" -o "$tmp/normal.raw"
curl -fsSL "$enhanced_url" -o "$tmp/enhanced.raw"

for kind in normal enhanced; do
  sed -E 's/[[:space:]]//g' "$tmp/$kind.raw" | grep -vE '^(#|$)' | LC_ALL=C sort -u > "$tmp/$kind.txt"
  test -s "$tmp/$kind.txt" || { echo "empty $kind domain list" >&2; exit 1; }
  if grep -vqE '^[A-Za-z0-9._-]+$' "$tmp/$kind.txt"; then
    echo "invalid domain in $kind list" >&2
    exit 1
  fi
done

jq -n \
  --rawfile normal "$tmp/normal.txt" \
  --rawfile enhanced "$tmp/enhanced.txt" \
  '{
    revoke_guard_normal_domains: ($normal | split("\n") | map(select(length > 0))),
    revoke_guard_enhanced_domains: ($enhanced | split("\n") | map(select(length > 0)))
  }' > "$out"
