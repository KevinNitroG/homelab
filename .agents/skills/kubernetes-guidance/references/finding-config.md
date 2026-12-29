# Finding Configuration

| Task | Location |
|------|----------|
| Add/modify an app | `apps/<app>/kustomization.yaml` + create Flux Kustomization CRD |
| Add sub-app | Create `apps/<app>/<sub>/` with manifests, add Flux Kustomization CRD in parent |
| Configure database backup | `apps/cnpg-system/cluster/` (central CNPG cluster) |
| Add Helm chart | Create `apps/<app>/repos/<chart>.yaml` (HelmRepository) |
| Add Grafana dashboard | `apps/monitoring/grafana/dashboard/<name>.yaml` |
| Add Grafana datasource | `apps/monitoring/grafana/datasource/<name>.yaml` |
| Add shared variables | `components/clustersettings/configmap.yaml` or `secret.sops.yaml` |
| Deploy an app | Add its directory to `apps/kustomization.yaml` and define its workload Flux Kustomization under `apps/<app>/` |
| Configure HTTP scale-to-zero | `apps/keda/` and the app's `httproute.yaml`, `interceptorroute.yaml`, and `scaledobject.yaml` |
| Add a custom CoreDNS record | `apps/kube-system/coredns/coredns-custom.configmap.yaml` (`homelab.server` key), plus `terraform/modules/nextdns/home.tf` for LAN rewrites |
