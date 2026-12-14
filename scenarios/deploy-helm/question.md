# Manage releases with Helm

A Helm chart is available at `/opt/course/deploy-helm/charts/webapp`.
Work in namespace `helm-ns`:

1. Delete the release **`legacy-app`**.
2. Install a release named **`shop`** from the chart with **2 replicas**
   (value `replicaCount`).
3. Upgrade `shop` so it runs image tag **`1.27`** (value `image.tag`), keeping 2 replicas.

`helm -n helm-ns list` must show only `shop`, at revision 2 or later.
