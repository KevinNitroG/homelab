# Helm Values ConfigMaps

Generate Helm values ConfigMaps with Kustomize's default hash suffix and add a `kustomizeconfig.yaml` nameReference for ConfigMap and Secret references at `HelmRelease` path `spec/valuesFrom/name` (see `apps/kite/kite/`). Kustomize then updates the HelmRelease reference when values change, without a reloader. References embedded inside a generated values file are not rewritten; keep those separately generated ConfigMaps' names stable when necessary, as with `recyclarr-config`.
