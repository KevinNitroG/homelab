# Adding a New App

1. Create `apps/<app>/kustomization.yaml` with `namespace:` set
2. Create `apps/<app>/<sub>/` with HelmRelease, values, kustomizeconfig
3. Create `apps/<app>/<sub>/kustomization.yaml` with resources + configMapGenerator
4. Create `apps/<app>/repos/<chart>.yaml` if using Helm charts
5. Create Flux Kustomization CRD at `apps/<app>/<app>.yaml` with `decryption`, `postBuild`, `dependsOn`
6. Add to `apps/kustomization.yaml` resources list
7. Add the namespace to `cluster/namespaces.yaml`
8. Include `components: [../../components/clustersettings/]` in the app kustomization.yaml if the app needs shared config
