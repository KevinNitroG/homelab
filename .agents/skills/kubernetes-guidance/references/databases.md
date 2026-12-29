# CNPG Backup Configuration

All databases use the **plugin method** with Barman Cloud:

- **Method**: `plugin` (not `barmanObjectStore`)
- **Plugin**: `barman-cloud.cloudnative-pg.io`
- **Configuration Location**: `apps/cnpg-system/cluster/cluster.yaml`

## Current Databases with CNPG:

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
