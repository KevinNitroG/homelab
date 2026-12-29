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

## References

Load only the reference you need:

- `references/structure.md` — Full `apps/`, `cluster/`, `components/` directory trees, Flux Kustomization CRD fields, and Flux dependency ordering graph.
- `references/finding-config.md` — Where each kind of configuration lives.
- `references/home-lan-dns.md` — Home LAN DNS (split-horizon) setup and hostname rules.
- `references/adding-new-app.md` — Step-by-step checklist for adding an app.
- `references/helm-values-configmaps.md` — Helm values ConfigMaps with Kustomize hash suffix and nameReference.
- `references/keda-scale-to-zero.md` — KEDA HTTP scale-to-zero configuration and caveats.
- `references/databases.md` — CNPG backup configuration, current database list, roles/credentials and TLS notes.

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
| "How do I add a new app?" | See `references/adding-new-app.md` |
| "What gets deployed?" | `cluster/apps.yaml` → `apps/kustomization.yaml` → `apps/<app>/*.yaml` → workload directories |
| "Where are namespaces defined?" | `cluster/namespaces.yaml` |
| "Where are shared variables?" | `components/clustersettings/` |
| "Where is the Grafana database?" | `apps/cnpg-system/cluster/` (database `grafana`) |
| "Which apps use SOPS?" | Apps with `.secret.sops.yaml` files need `decryption` in their Flux Kustomization |
| "Where is detailed structure / dependency order?" | `references/structure.md` |
| "Where are DB/backup details?" | `references/databases.md` |
| "HTTP scale-to-zero?" | `references/keda-scale-to-zero.md` |
| "Finding any config?" | `references/finding-config.md` |
| "LAN DNS / hostname setup?" | `references/home-lan-dns.md` |
| "Helm values ConfigMaps?" | `references/helm-values-configmaps.md` |
