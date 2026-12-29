---
name: kubernetes-guidance
description: Guidance for working with Kubernetes resources in this homelab Flux repository. Use when navigating, modifying, or deploying K8s apps, Flux Kustomizations, CNPG databases, Helm charts, or SOPS secrets.
---

# Homelab Kubernetes Structure Guide

This document provides a routing map of the Kubernetes directory structure for agents and developers to quickly understand the organization and find relevant components.

## Directory Overview

```
kubernetes/
├── apps/           # Application deployments and Flux Kustomizations
├── cluster/        # Flux bootstrap entry point + namespace definitions
└── components/     # Shared Kustomize Components (clustersettings)
```

## Architecture Pattern

This repo uses Flux Kustomization CRDs to reconcile application manifests:

1. **Cluster tier** (`cluster/`) — Flux bootstrap, namespace definitions, and the `apps` Flux Kustomization.
2. **App tier** (`apps/<app>/`) — Flux Kustomization CRDs that point to workload directories.
3. **Workload tier** (`apps/<app>/<sub>/`) — Kubernetes manifests, HelmReleases, secrets, and other resources.

Flux reconciles from `cluster/flux-system/gotk-sync.yaml` → `cluster/apps.yaml` → `apps/kustomization.yaml` → `apps/<app>/*.yaml` → `apps/<app>/<sub>/`. There is no `cluster/apps/` tier.

## Detailed Structure

### 1. `apps/` - Application Layer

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

### 2. `cluster/` - Flux Bootstrap Entry Point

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

### 3. `components/` - Shared Kustomize Components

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

## HTTP Scale-to-Zero

See `docs/keda-http-scale-to-zero.md` for configuration details, verification status, live tests, and rollback.

- KEDA core and the HTTP add-on run in `keda`. The `keda-http` Flux Kustomization depends on `keda-core`; `keda-grant` depends on `default-gatewayapi`.
- File Browser, DbGate, Glance, Kite, and Redpanda Console have an `InterceptorRoute` and an `external-push` ScaledObject alongside their workload. Their Flux Kustomizations depend on `keda-http` and `keda-grant`, and use health-check expressions for both resources.
- HTTPS routes point to `keda-add-ons-http-interceptor-proxy:8080` across namespaces. `apps/keda/grant/referencegrant.yaml` permits those references. The interceptor forwards to each original Service; preserve hostnames, redirects, and Gateway authorization.
- The ScaledObjects target Deployments with zero to one replica and a 300-second cooldown. Avoid declaring Deployment `spec.replicas`; Kite and Redpanda use Helm post-render patches to remove it.
- The route and ScaledObject reconcile together, without guaranteed creation order. Verify the generated HPA uses the HTTP scaler's external metric, not CPU, before relying on wake-from-zero. A ready Flux Kustomization alone does not prove the request path works.
- When adding an app, include readiness, the HTTPS backend, both KEDA resources, dependencies, health checks, and an allowed namespace in the ReferenceGrant. Test both hostnames, authorization, cold starts, scale-down, and any long-running requests. Before rollback, set `minReplicaCount: 1` and verify a ready backend before restoring direct routing and removing the ScaledObject.

## CNPG Backup Configuration

All databases use the **plugin method** with Barman Cloud:

- **Method**: `plugin` (not `barmanObjectStore`)
- **Plugin**: `barman-cloud.cloudnative-pg.io`
- **Configuration Location**: `apps/cnpg-system/cluster/cluster.yaml`

### Current Databases with CNPG:

| Database | Location | Cluster Name |
|----------|----------|--------------|
| `authentik` | `apps/cnpg-system/cluster/` | `cnpg-cluster` (database `authentik`) |
| `kite` | `apps/cnpg-system/cluster/` | `cnpg-cluster` (database `kite`) |
| `grafana` | `apps/cnpg-system/cluster/` | `cnpg-cluster` (database `grafana`) |
| `prowlarr` | `apps/cnpg-system/cluster/` | `cnpg-cluster` (databases `prowlarr_main`, `prowlarr_log`) |
| `sonarr` | `apps/cnpg-system/cluster/` | `cnpg-cluster` (databases `sonarr_main`, `sonarr_log`) |
| `radarr` | `apps/cnpg-system/cluster/` | `cnpg-cluster` (databases `radarr_main`, `radarr_log`) |
| `bazarr` | `apps/cnpg-system/cluster/` | `cnpg-cluster` (database `bazarr`) |

The central `cnpg-cluster` is a single-instance PostgreSQL 18 cluster in `cnpg-system`, with per-app managed roles and `Database` resources. The read-write endpoint is `cnpg-cluster-rw.cnpg-system.svc.cluster.local:5432`. Application role credentials originate in `apps/cnpg-system/cluster/roles.secret.sops.yaml` and must also be synchronized to the relevant consumer secrets; Grafana uses `apps/monitoring/grafana-clustersettings.secrets.sops.yaml` and Authentik uses `apps/authentik/authentik-clustersettings.secret.sops.yaml` in `flux-system` for Flux substitution. The `dbgate` superuser is managed by CNPG with credentials in `apps/cnpg-system/cluster/dbgate.secret.sops.yaml`; its saved DbGate connection must be updated separately when the password changes. Grafana and Authentik use `require` TLS mode, which encrypts but does not verify the server certificate or hostname. The central Barman ObjectStore has a distinct archive identity and daily backups. Cluster-wide recovery requires an isolated restore followed by logical extraction for individual databases. The retired Kite, Grafana, and Authentik clusters' R2 archives remain; their manifests and encrypted credentials can be recovered from Git history. Authentik's source had historical WAL archive failures, and the encrypted logical cutover dump is not proof of PITR recovery.

Prowlarr, Sonarr, Radarr and Bazarr use namespace-local encrypted PostgreSQL secrets under `apps/files/<app>/`. Their connections use TLS `require` without guaranteed server identity verification. Their original SQLite files and config PVCs are retained; rolling back after cutover requires preserving or replaying PostgreSQL writes. Sonarr and Radarr SQLite logs were retained but not imported because database logging was disabled.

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

## Navigation Guide

### Finding Configuration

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

### Home LAN DNS (Split-Horizon)

Home DNS has two layers that must stay consistent when adding, changing, or removing a `kev` or `kevinnitro.id.vn` hostname:

1. **In-cluster split-horizon DNS** — `apps/kube-system/coredns/coredns-custom.configmap.yaml` (`homelab.server` key) uses the `hosts` plugin to return `${LAN_IP_1}` for homelab names. k3s CoreDNS (`10.43.0.10`) imports it via `/etc/coredns/custom/*.server`.
2. **NextDNS home profile** — `terraform/modules/nextdns/home.tf` (`nextdns_rewrites.home`) rewrites the same names to `${LAN_IP_1}` for devices using NextDNS directly. Review `terraform plan` after changes; rewrites also apply to descendant names.

`coredns-lan` (`apps/kube-system/coredns/coredns-lan.deployment.yaml`) is the LAN resolver: hostNetwork on `kevblink`, bound to `${LAN_IP_1}:53`. It forwards `${LOCAL_DOMAIN}`/`${PUBLIC_DOMAIN}` to kube-dns (`10.43.0.10`) and everything else to the NextDNS home profile over DoT. If the NextDNS profile changes, update its DoT server name/IPs in `coredns-lan.configmap.yaml`.

When adding a homelab hostname:

- Add/remove the `hosts` entry in `coredns-custom.configmap.yaml` (for example `${LAN_IP_1} app.${PUBLIC_DOMAIN}`) and keep `nextdns_rewrites.home` in sync.
- Include non-HTTPRoute infrastructure names too: `kubernetes`, `flux-webhook`, and `ssh` under `${PUBLIC_DOMAIN}` as well as app hostnames.
- Missing records fall through to public DNS. From home LAN, a public result usually times out because hairpin NAT is unavailable. For example, `kubectl --context kevblink` uses `https://kubernetes.${PUBLIC_DOMAIN}:6443` and needs the rewrite; `kevblink-local` points directly at `192.168.28.25:6443`.

### Adding a New App

1. Create `apps/<app>/kustomization.yaml` with `namespace:` set
2. Create `apps/<app>/<sub>/` with HelmRelease, values, kustomizeconfig
3. Create `apps/<app>/<sub>/kustomization.yaml` with resources + configMapGenerator
4. Create `apps/<app>/repos/<chart>.yaml` if using Helm charts
5. Create Flux Kustomization CRD at `apps/<app>/<app>.yaml` with `decryption`, `postBuild`, `dependsOn`
6. Add to `apps/kustomization.yaml` resources list
7. Add the namespace to `cluster/namespaces.yaml`
8. Include `components: [../../components/clustersettings/]` in the app kustomization.yaml if the app needs shared config

### Helm Values ConfigMaps

Generate Helm values ConfigMaps with Kustomize's default hash suffix and add a `kustomizeconfig.yaml` nameReference for ConfigMap and Secret references at `HelmRelease` path `spec/valuesFrom/name` (see `apps/kite/kite/`). Kustomize then updates the HelmRelease reference when values change, without a reloader. References embedded inside a generated values file are not rewritten; keep those separately generated ConfigMaps' names stable when necessary, as with `recyclarr-config`.

## SOPS Encryption/Decryption

This repo uses `sops` with age encryption (key: `age1ytym...f2sy4`). The `.sops.yaml` config has two relevant rules:

- `kubernetes/.*\.sops\.ya?ml` — encrypts `^(data|stringData)$` (K8s secrets with `stringData` or `data`)
- `kubernetes/.*values\.sops\.ya?ml` — encrypts `^(.*)$` (Helm values files, everything)

**Commands:**

```bash
# Encrypt a new secret (in-place)
sops encrypt -i kubernetes/apps/<app>/<sub>/<file>.sops.yaml

# Decrypt to view contents (stdout)
sops decrypt kubernetes/apps/<app>/<sub>/<file>.sops.yaml

# Edit a SOPS file in-place (decrypts, opens $EDITOR, re-encrypts)
sops kubernetes/apps/<app>/<sub>/<file>.sops.yaml
```

**Workflow:**
1. Create the plain `secret.yaml` (or `values.yaml`) with `stringData`/`data` as normal
2. Rename to `<name>.secret.sops.yaml` or `<name>.sops.yaml` (must match `.sops.yaml` regex)
3. Run `sops encrypt -i <file>`
4. Update the sub-app kustomization.yaml to reference `./<file>.sops.yaml`
5. The app-level Flux Kustomization CRD must have `decryption: provider: sops` + `secretRef: sops-age`

## Environment Variables & Secrets

- Shared config: `components/clustersettings/configmap.yaml` + `secret.sops.yaml`
- App-specific: `apps/<app>/<app>-clustersettings.secret.sops.yaml` (SOPS-encrypted)
- Flux substitutes variables via `postBuild.substituteFrom` at reconcile time
- SOPS secrets are decrypted by Flux using the `sops-age` Secret

## Quick Lookup

| Question | Answer |
|----------|--------|
| "Where is Kite configured?" | `apps/kite/kite/` (HelmRelease + values) |
| "Where are Kite backups defined?" | `apps/cnpg-system/cluster/` (shared cluster backup) |
| "How do I add a new app?" | See "Adding a New App" above |
| "What gets deployed?" | `cluster/apps.yaml` → `apps/kustomization.yaml` → `apps/<app>/*.yaml` → workload directories |
| "Where are namespaces defined?" | `cluster/namespaces.yaml` |
| "Where are shared variables?" | `components/clustersettings/` |
| "Where is the Grafana database?" | `apps/cnpg-system/cluster/` (database `grafana`) |
| "Which apps use SOPS?" | Apps with `.secret.sops.yaml` files need `decryption` in their Flux Kustomization |
