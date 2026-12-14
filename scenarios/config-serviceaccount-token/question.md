# ServiceAccount token for an external audience

In namespace `config-serviceaccount-token`:

1. Create a ServiceAccount `metrics-agent` that does **not** automatically mount its API
   token into pods (`automountServiceAccountToken: false` on the ServiceAccount).
2. Create a Pod `agent` (image `busybox:1.36`, command `sleep 3600`, container name `agent`)
   that uses ServiceAccount `metrics-agent` and mounts a **projected** ServiceAccount token:
   - volume name `vault-token`, mounted at `/var/run/secrets/vault`
   - audience `vault.ckad.io`
   - `expirationSeconds: 3600`
   - file name (path) `token`, so the token is at `/var/run/secrets/vault/token`

The pod must not get the default API token at `/var/run/secrets/kubernetes.io/serviceaccount`.
