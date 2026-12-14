# Helm: values file, template and get values

A Helm chart is available at `/opt/course/deploy-helm-values/charts/inventory`.
Inspect its default values first.

1. Write a values file `/opt/course/deploy-helm-values/values-prod.yaml` that sets:
   - `replicaCount` to `3`
   - `image.tag` to `1.27`
   - `config.logLevel` to `debug`
2. Install a release named **`inventory`** in namespace **`deploy-helm-values`** from
   the chart **using that values file** (`-f`).
3. Render the chart with the same release name, namespace and values file using
   `helm template` and save the output to
   `/opt/course/deploy-helm-values/rendered.yaml`.
4. Save the output of `helm get values` for the release to
   `/opt/course/deploy-helm-values/user-values.yaml`.

The release must end up with 3 ready pods running `nginx:1.27`.
