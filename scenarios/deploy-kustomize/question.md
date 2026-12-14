# Kustomize overlay for production

A Kustomize base lives in `/opt/course/deploy-kustomize/base` (Deployment `api` and
Service `api`). **Do not modify the base.**

Create an overlay in `/opt/course/deploy-kustomize/overlays/prod/` whose
`kustomization.yaml`:

- uses the base (`../../base`)
- deploys into namespace `kustomize-prod`
- runs **3** replicas of `api`
- replaces the image `nginx` with tag **`1.27`**
- adds the label `env=prod` to all resources

Apply the overlay to the cluster with `kubectl`.
