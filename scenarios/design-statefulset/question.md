# StatefulSet with headless Service and per-pod storage

In namespace `design-statefulset` create:

1. A **headless** Service `web` with selector `app=web` and a port named `http`
   (`80` -> `80`).
2. A **StatefulSet** `web` that uses the Service `web` for its network identity:
   - `2` replicas, pod label `app=web`
   - container `nginx`, image `nginx:1.27`, container port `80` named `http`
   - a `volumeClaimTemplates` entry named `www`: access mode `ReadWriteOnce`,
     StorageClass `standard`, `20Mi`, mounted at `/usr/share/nginx/html`

Both pods (`web-0`, `web-1`) must be ready, each with its own Bound PVC, and the names
`web-0.web` and `web-1.web` must resolve inside the namespace.
