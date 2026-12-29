# Detailed Kubernetes Structure

Detailed directory trees for the three tiers, plus Flux Kustomization CRD fields.

## 1. `apps/` - Application Layer

Each app is self-contained with its own Flux Kustomization CRDs, Helm charts, secrets, and repos.

```
apps/
├── kustomization.yaml          # Aggregates all app-level kustomizations
│
├── authentik/                  # Authentik SSO + PostgreSQL (CNPG)
│   ├── authentik.yaml          # Flux Kustomization → authentik/authentik/
│   ├── kustomization.yaml      # Kustomize: sets namespace, includes sub-apps + repos
│   ├── authentik-clustersettings.secret.sops.yaml
│   ├── authentik/              # HelmRelease, httproute, values, kustomizeconfig
│   └── repos/                  # HelmRepository (authentik.helm.yaml)
│
├── cert-manager/               # cert-manager + Cloudflare/Local issuers
│   ├── cert-manager.yaml       # Flux Kustomization → cert-manager/cert-manager/
│   ├── kustomization.yaml
│   ├── cert-manager/           # HelmRelease, certificates, clusterissuers, secrets
│   └── repos/                  # HelmRepository (jetstack.helm.yaml)
│
├── cloudflare-ddns/            # Dynamic DNS controller
│   ├── cloudflare-ddns.yaml    # Flux Kustomization → cloudflare-ddns/cloudflare-ddns/
│   ├── kustomization.yaml
│   └── cloudflare-ddns/        # Deployment + SOPS secret
│
├── cnpg-system/                # CloudNativePG operator, central cluster + Barman plugin
│   ├── cluster.yaml            # Flux Kustomization → cnpg-system/cluster/
│   ├── cluster/                # Shared cluster, databases, roles, backups and monitoring
│   ├── cnpg.yaml               # Flux Kustomization → cnpg-system/cnpg/
│   ├── artifacts.yaml          # Flux Kustomization → cnpg-system/artifacts/
│   ├── plugin-barman-cloud.yaml # Flux Kustomization → cnpg-system/plugin-barman-cloud/
│   ├── kustomization.yaml
│   ├── cnpg/                   # HelmRelease
│   ├── artifacts/              # ImageCatalog
│   ├── plugin-barman-cloud/    # HelmRelease
│   └── repos/                  # HelmRepository (cnpg.oci, artifacts.git, plugin-barman-cloud.oci)
│
├── dbgate/                     # Database management GUI
│   ├── dbgate.yaml             # Flux Kustomization → dbgate/dbgate/
│   ├── kustomization.yaml
│   └── dbgate/                 # Deployment, Service, PVC, HTTPRoute, KEDA resources
│
├── default/                    # Gateway API CRDs
│   ├── gatewayapi.yaml         # Flux Kustomization → default/gateway/
│   ├── kustomization.yaml
│   └── gateway/                # Gateway API experimental-install.yaml
│
├── files/                      # File services and media applications
│   ├── filebrowser.yaml        # Flux Kustomization → files/filebrowser/
│   ├── filebrowser/            # Deployment, Service, HTTPRoute, KEDA resources
│   ├── aria2.yaml, metube.yaml, rclone.yaml
│   ├── recyclarr/              # Official Helm CronJob, chart values and Sonarr/Radarr profiles
│   ├── seerr.yaml, seerr/      # Seerr HelmRelease, persistent config, and public/local HTTPRoutes
│   ├── kavita.yaml, kavita/    # Book reader, config PVC, public/local HTTPRoutes and KEDA
│   ├── shelfmark.yaml, shelfmark/ # Book search and downloads, shared files-data and Authentik OIDC
│   └── kustomization.yaml
│
├── glance/                     # Glance dashboard
│   ├── glance.yaml             # Flux Kustomization → glance/glance/
│   ├── kustomization.yaml
│   └── glance/                 # Deployment, Service, PVC, httproute, config, SOPS secret
│
├── grafana-operator/           # Grafana Operator (manages Grafana instances)
│   ├── grafana-operator.yaml   # Flux Kustomization → grafana-operator/grafana-operator/
│   ├── kustomization.yaml
│   ├── grafana-operator/       # HelmRelease, values, kustomizeconfig
│   └── repos/                  # HelmRepository (grafana-operator.oci)
│
├── istio-system/               # Istio service mesh (base, cni, istiod, ztunnel, gateway, certs)
│   ├── base.yaml               # Flux Kustomization → istio-system/base/
│   ├── cert-manager.yaml       # Flux Kustomization → istio-system/cert-manager/
│   ├── cni.yaml                # Flux Kustomization → istio-system/cni/
│   ├── gateway.yaml            # Flux Kustomization → istio-system/gateway/
│   ├── istiod.yaml             # Flux Kustomization → istio-system/istiod/
│   ├── ztunnel.yaml            # Flux Kustomization → istio-system/ztunnel/
│   ├── kustomization.yaml
│   ├── base/                   # HelmRelease (istio-base)
│   ├── cert-manager/           # Certificates for istio
│   ├── cni/                    # HelmRelease (istio-cni)
│   ├── gateway/                # Gateway resource + ReferenceGrant
│   ├── istiod/                 # HelmRelease (istiod), values, kustomizeconfig
│   ├── ztunnel/                # HelmRelease (ztunnel), values, kustomizeconfig
│   └── repos/                  # HelmRepository (base.oci, cni.oci, istiod.oci, ztunnel.oci)
│
├── keda/                       # KEDA core, HTTP add-on, and Gateway API grant
│   ├── core.yaml               # Flux Kustomization → keda/core/
│   ├── http.yaml               # Flux Kustomization → keda/http/; depends on keda-core
│   ├── grant.yaml              # Flux Kustomization → keda/grant/; depends on default-gatewayapi
│   ├── core/, http/            # HelmReleases; HTTP add-on values in http/values.yaml
│   ├── grant/                  # ReferenceGrant for the interceptor proxy
│   ├── repository.yaml         # HelmRepository
│   └── kustomization.yaml
│
├── kite/                       # Kite app + PostgreSQL (CNPG)
│   ├── kite.yaml               # Flux Kustomization → kite/kite/
│   ├── kustomization.yaml
│   ├── kite/                   # HelmRelease, httproute, SOPS secret, values
│   └── repos/                  # HelmRepository (kite.oci)
│
├── kube-system/                # Namespace-named infra apps (kube-system)
│   ├── coredns.yaml            # Flux Kustomization → kube-system/coredns/
│   ├── intel-gpu-plugin.yaml   # Flux Kustomization → kube-system/intel-gpu-plugin/
│   ├── kustomization.yaml
│   └── coredns/                # coredns-custom ConfigMap + coredns-lan LAN resolver
│
├── monitoring/                 # Full observability stack
│   ├── alloy.yaml              # Flux Kustomization → monitoring/alloy/
│   ├── grafana.yaml            # Flux Kustomization → monitoring/grafana/
│   ├── kube-prometheus-stack.yaml # Flux Kustomization → monitoring/kube-prometheus-stack/
│   ├── loki.yaml               # Flux Kustomization → monitoring/loki/
│   ├── tempo.yaml              # Flux Kustomization → monitoring/tempo/
│   ├── prometheus-operator-crds.yaml # Flux Kustomization → monitoring/prometheus-operator-crds/
│   ├── kustomization.yaml
│   ├── alloy/                  # Grafana Alloy (metrics/logs collection), httproute
│   ├── grafana/                # Grafana instance + PostgreSQL (CNPG) + dashboards/datasources/folders
│   │   ├── dashboard/          # Grafana Dashboard CRDs (14 dashboards)
│   │   ├── datasource/         # GrafanaDatasource CRDs (prometheus, loki, tempo, alertmanager)
│   │   ├── folder/             # GrafanaFolder CRDs (kubernetes, logging, monitoring, programming, storage)
│   │   └── grafana/            # Grafana CRD, httproute, admin-creds secret
│   ├── kube-prometheus-stack/  # Prometheus + Alertmanager + node-exporter
│   ├── loki/                   # Log aggregation
│   ├── tempo/                  # Distributed tracing
│   └── repos/                  # HelmRepositories (grafana.helm, kube-prometheus-stack.oci, loki.oci, tempo.oci, prometheus-operator-crds.oci)
│
├── notopia/                    # Flux Kustomizations sourcing the Notopia repository
│   ├── notopia-grafana.yaml     # Notopia GrafanaFolder and dashboards; depends on monitoring-grafana
│   └── ...
│
├── redpanda/                   # Redpanda streaming platform
│   ├── redpanda.yaml           # Flux Kustomization → redpanda/redpanda/
│   ├── kustomization.yaml
│   ├── redpanda/               # HelmRelease, httproute, values
│   └── repos/                  # HelmRepository (redpanda.helm)
│
├── reloader/                   # Reloader (auto-restart on secret/configmap changes)
│   ├── reloader.yaml           # Flux Kustomization → reloader/reloader/
│   ├── kustomization.yaml
│   ├── reloader/               # HelmRelease
│   └── repos/                  # HelmRepository (reloader.helm)
│
└── rustfs/                     # RustFS (S3-compatible storage)
    ├── rustfs.yaml             # Flux Kustomization → rustfs/rustfs/
    ├── kustomization.yaml
    ├── rustfs-clustersettings.secret.sops.yaml
    ├── rustfs/                 # HelmRelease, httproute, values
    └── repos/                  # HelmRepository (rustfs.helm)
```

## 2. `cluster/` - Flux Bootstrap Entry Point

```
cluster/
├── apps.yaml                 # Flux Kustomization: points to kubernetes/apps/ with SOPS decryption
├── clustersettings.yaml      # Flux Kustomization for shared cluster settings
├── namespaces.yaml           # All namespace definitions (single file)
└── flux-system/              # Flux bootstrap manifests
    ├── gotk-components.yaml
    ├── gotk-sync.yaml        # Root: points to kubernetes/cluster/
    └── kustomization.yaml
```

**Key Concepts:**

- `cluster/flux-system/gotk-sync.yaml` is the **Flux root** — points to `kubernetes/cluster/`
- `cluster/apps.yaml` (Flux Kustomization) → builds `kubernetes/apps/` with SOPS decryption
- `apps/<app>/*.yaml` define workload Flux Kustomizations, dependencies, and decryption where needed
- `cluster/namespaces.yaml` centralizes all namespace definitions

## 3. `components/` - Shared Kustomize Components

```
components/
└── clustersettings/
    ├── kustomization.yaml    # Component type (not Kustomization)
    ├── configmap.yaml        # Shared ConfigMap for variable substitution
    └── secret.sops.yaml      # Shared SOPS-encrypted Secret for variable substitution
```

**Usage:** Apps include this via `components: [../../components/clustersettings/]` in their kustomization.yaml. This injects shared ConfigMap/Secret into the rendered manifests for Flux `postBuild.substituteFrom`.

## Flux Kustomization CRD Fields

Each Flux Kustomization CRD should have these fields:

| Field | Purpose | Required |
|-------|---------|----------|
| `decryption` | SOPS decryption provider + secretRef | Yes (if app has .sops.yaml files) |
| `postBuild.substituteFrom` | Variable substitution from ConfigMap/Secret | Yes (if app uses `${VARIABLE}` syntax) |
| `dependsOn` | Flux dependency ordering | Yes (if app depends on another) |
| `namespace` | Target namespace | No (set in kustomization.yaml instead) |

**Standard substituteFrom chain:**
```yaml
postBuild:
  substituteFrom:
    - kind: Secret
      name: clustersetting
    - kind: ConfigMap
      name: clustersetting
```

Some apps also include app-specific clustersettings (e.g., `authentik-clustersettings`, `rustfs-clustersettings`).

## Dependency Chain

```
gatewayapi
├── keda-grant
├── istio-system
│   ├── istio-system-base → cni, istiod, ztunnel
│   ├── istio-system-gateway
│   └── istio-system-cert-manager
├── dbgate
├── glance
├── redpanda
├── rustfs
├── monitoring-alloy
├── monitoring-grafana (also depends on grafana-operator)
├── monitoring-kube-prometheus-stack (also depends on prometheus-operator-crds)
└── app-kite (also depends on istio-system, cnpg-system)

cert-manager
└── cnpg-system
    └── cnpg-system-cnpg → cnpg-system-plugin-barman-cloud
        └── cnpg-system-cluster → authentik-authentik, kite-kite, monitoring-grafana

keda-core → keda-http
kube-system-intel-gpu-plugin → files-jellyfin (Jellyfin requests gpu.intel.com/i915 on kevblink)
keda-http + keda-grant → files-filebrowser, dbgate-dbgate, glance-glance, kite-kite, redpanda-redpanda
```

Arrows show dependency ordering, not a complete dependency list. Check each Flux Kustomization for its current `dependsOn`.
