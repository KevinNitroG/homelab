# HTTP Scale-to-Zero

See `docs/keda-http-scale-to-zero.md` for configuration details, verification status, live tests, and rollback.

- KEDA core and the HTTP add-on run in `keda`. The `keda-http` Flux Kustomization depends on `keda-core`; `keda-grant` depends on `default-gatewayapi`.
- File Browser, DbGate, Glance, Kite, and Redpanda Console have an `InterceptorRoute` and an `external-push` ScaledObject alongside their workload. Their Flux Kustomizations depend on `keda-http` and `keda-grant`, and use health-check expressions for both resources.
- HTTPS routes point to `keda-add-ons-http-interceptor-proxy:8080` across namespaces. `apps/keda/grant/referencegrant.yaml` permits those references. The interceptor forwards to each original Service; preserve hostnames, redirects, and Gateway authorization.
- The ScaledObjects target Deployments with zero to one replica and a 300-second cooldown. Avoid declaring Deployment `spec.replicas`; Kite and Redpanda use Helm post-render patches to remove it.
- The route and ScaledObject reconcile together, without guaranteed creation order. Verify the generated HPA uses the HTTP scaler's external metric, not CPU, before relying on wake-from-zero. A ready Flux Kustomization alone does not prove the request path works.
- When adding an app, include readiness, the HTTPS backend, both KEDA resources, dependencies, health checks, and an allowed namespace in the ReferenceGrant. Test both hostnames, authorization, cold starts, scale-down, and any long-running requests. Before rollback, set `minReplicaCount: 1` and verify a ready backend before restoring direct routing and removing the ScaledObject.
