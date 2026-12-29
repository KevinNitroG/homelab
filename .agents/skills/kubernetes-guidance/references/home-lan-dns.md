# Home LAN DNS (Split-Horizon)

Home DNS has two layers that must stay consistent when adding, changing, or removing a `kev` or `kevinnitro.id.vn` hostname:

1. **In-cluster split-horizon DNS** — `apps/kube-system/coredns/coredns-custom.configmap.yaml` (`homelab.server` key) uses the `hosts` plugin to return `${LAN_IP_1}` for homelab names. k3s CoreDNS (`10.43.0.10`) imports it via `/etc/coredns/custom/*.server`.
2. **NextDNS home profile** — `terraform/modules/nextdns/home.tf` (`nextdns_rewrites.home`) rewrites the same names to `${LAN_IP_1}` for devices using NextDNS directly. Review `terraform plan` after changes; rewrites also apply to descendant names.

`coredns-lan` (`apps/kube-system/coredns/coredns-lan.deployment.yaml`) is the LAN resolver: hostNetwork on `kevblink`, bound to `${LAN_IP_1}:53`. It forwards `${LOCAL_DOMAIN}`/`${PUBLIC_DOMAIN}` to kube-dns (`10.43.0.10`) and everything else to the NextDNS home profile over DoT. If the NextDNS profile changes, update its DoT server name/IPs in `coredns-lan.configmap.yaml`.

When adding a homelab hostname:

- Add/remove the `hosts` entry in `coredns-custom.configmap.yaml` (for example `${LAN_IP_1} app.${PUBLIC_DOMAIN}`) and keep `nextdns_rewrites.home` in sync.
- Include non-HTTPRoute infrastructure names too: `kubernetes`, `flux-webhook`, and `ssh` under `${PUBLIC_DOMAIN}` as well as app hostnames.
- Missing records fall through to public DNS. From home LAN, a public result usually times out because hairpin NAT is unavailable. For example, `kubectl --context kevblink` uses `https://kubernetes.${PUBLIC_DOMAIN}:6443` and needs the rewrite; `kevblink-local` points directly at `192.168.28.25:6443`.
