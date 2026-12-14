# Central PostgreSQL client TLS

This note records the current tradeoff and options for verifying the central CloudNativePG server. It is research for a future change, not an implementation plan or a decision to install another controller.

## Current state

- The central cluster is `cnpg-system/cnpg-cluster`. Its read-write endpoint is `cnpg-cluster-rw.cnpg-system.svc.cluster.local:5432`.
- The observed CNPG status identifies `cnpg-cluster-ca` in `cnpg-system` as the server CA Secret. The observed server certificate includes the full endpoint hostname in its DNS subject alternative names. Check cluster status again before implementing: certificate configuration and names may change.
- Bazarr, Prowlarr, Sonarr, Radarr, Grafana and Authentik are configured to require TLS. This encrypts traffic but does **not guarantee server identity or hostname verification**. Client drivers and their TLS options differ; assess each individually.
- A Bazarr rehearsal with its pinned image verified a disposable CA and hostname, including rejection of an untrusted CA and wrong hostname. A separate client verified the central endpoint. This is not a test of Bazarr using `verify-full` against the live central cluster.

TLS encryption alone does not prevent a client from connecting to an impersonated server. The intended stronger configuration is a trusted server CA plus hostname verification (called `verify-full` by libpq), provided each application's actual driver supports and uses it.

### Bazarr's client-certificate workaround

`kubernetes/apps/files/bazarr/deployment.yaml` sets `PGSSLMODE=require` and `PGSSLCERT=/tmp/postgresql.crt`. The latter was added in commit `26792d41` to avoid an inaccessible default client-certificate path. No certificate is mounted at that path; the file was absent when checked. It is an ad hoc workaround, not a CA or proof of verification.

`PGSSLCERT` identifies a **client certificate** for client authentication; `PGSSLROOTCERT` identifies a **trusted server CA** for libpq. They solve different problems. Adding a CA does not necessarily eliminate the client-certificate path issue. Before replacing the workaround, test the exact image and non-root application process, including how its driver handles an absent optional client certificate and an accessible home directory.

## Distributing the CA

Kubernetes pods cannot directly mount a Secret or ConfigMap from another namespace. Only the **public CA certificate** should be distributed to clients; never copy the CNPG CA private key into an application namespace or Git. Identify the correct public root certificate and key in the live Secret before use; do not assume a key name from a different issuer or CNPG configuration.

| Option | Benefits | Costs and risks |
| --- | --- | --- |
| Namespace-local ConfigMap managed in Git | Simple, no new controller; public certificates need not be secret | Manual updates and rotation; stale trust can break connections |
| trust-manager `Bundle` | Distributes a maintained trust bundle to selected namespaces; useful for several clients | Separate controller, CRD, RBAC and operational overhead; source lives in its configured trust namespace; syncing a changed source is not by itself a safe CA-rotation strategy |
| Another sync controller or narrowly scoped job | Can propagate the public certificate automatically | Additional code/controller, RBAC, lifecycle and monitoring; verify it copies only the certificate and handles failures and rotation |
| External CA / cert-manager-issued CNPG server certificate | May align PostgreSQL with an existing PKI and distribution process | Requires supported CNPG certificate configuration, correct service SANs, renewal and a separate trust distribution strategy; cert-manager alone does not distribute trust to app namespaces |
| Keep current TLS `require` | No change or new infrastructure | Encrypted traffic, but no assured server identity; the Bazarr workaround remains |

For one or two clients, a manually maintained ConfigMap is the simplest starting point. For multiple namespaces or a broader PKI, evaluate trust-manager. Neither has been selected. If using trust-manager, explicitly restrict target namespaces, review the controller's access to source Secrets, and consider a separately managed public-CA source rather than granting access to the CA private key. Kubernetes RBAC grants access to a Secret resource, not just one key.

## Rotation and validation

Before enabling verification:

1. Confirm the live server CA, its chain, expiration, endpoint SANs, and each client's actual driver and TLS settings. Distribute only the required public trust anchors and mount them read-only at a path readable by the application user.
2. Plan **overlapping trust** for CA changes: distribute old and new roots together, verify clients have received and loaded them, rotate the server certificate, then remove the old root after all clients have switched. Automatic synchronization of a single changing CA source can remove the old root too early. Check CNPG's actual certificate renewal and CA rotation behavior before planning.
3. Test each pinned application with the real endpoint and its own credentials. Verify successful reads and writes, restart/reconnect, and failure with a wrong hostname or untrusted CA. Check certificate-file permissions and whether the process reloads changed files or needs a restart; avoid `subPath` mounts if relying on automatic projected-volume updates.
4. Roll out one application at a time through Flux, retain a rollback path, and monitor connection errors and certificate expiry. `require` is an encryption-only fallback, not equivalent to verified TLS.

For libpq specifically, `PGSSLROOTCERT` and `PGSSLMODE=verify-full` are relevant; other drivers may require different names, a connection string, or another trust-store format. Libpq can sometimes validate a CA with `require` when a root certificate exists, but this compatibility behavior should not be relied upon as an explicit verification policy and does not provide hostname verification.

## References

- [PostgreSQL 18: libpq SSL support](https://www.postgresql.org/docs/18/libpq-ssl.html)
- [CloudNativePG certificate management](https://cloudnative-pg.io/docs/current/certificates/)
- [trust-manager: sources, targets and safe CA rotation](https://cert-manager.io/docs/trust/trust-manager/)
- [Kubernetes ConfigMaps and projected volume updates](https://kubernetes.io/docs/concepts/configuration/configmap/)
