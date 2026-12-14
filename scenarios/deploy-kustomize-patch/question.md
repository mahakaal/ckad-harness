# Kustomize: patch, generator and prefix

A Kustomize base for Deployment `api` and Service `api` exists in
`/opt/course/deploy-kustomize-patch/app/base`. Do **not** modify the base.

Create an overlay in **`/opt/course/deploy-kustomize-patch/app/overlays/prod`**
(file `kustomization.yaml` plus any patch files) that:

1. Uses the base as resource and deploys into namespace **`deploy-kustomize-patch`**.
2. Prefixes all resource names with **`prod-`**.
3. Generates a ConfigMap named **`api-config`** (`configMapGenerator`, keep the
   default hash suffix) with the literals `LOG_LEVEL=warn` and `FEATURE_SEARCH=on`.
4. Patches Deployment `api`, container `api`:
   - resources: requests `cpu=50m,memory=64Mi`, limits `cpu=200m,memory=128Mi`
   - environment variable `APP_ENV=prod`
   - all keys of the generated ConfigMap as environment variables (`envFrom`)

Apply the overlay with `kubectl apply -k`. The 2 replicas of `prod-api` must be ready
and their containers must actually see `LOG_LEVEL=warn`.
