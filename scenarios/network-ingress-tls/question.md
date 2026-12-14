# Ingress with TLS, Exact path and default backend

Namespace `network-ingress-tls` contains the TLS Secret `portal-tls` (type
`kubernetes.io/tls`, certificate for `portal.ckad.local`) and the Services `portal-web`
(port 80), `portal-health` (port 8080) and `portal-default` (port 80).

Create an Ingress named `portal` with ingress class `nginx`:

- **TLS** for host `portal.ckad.local` using Secret `portal-tls`,
- host `portal.ckad.local`:
  - path `/` (pathType `Prefix`) → Service `portal-web` port `80`,
  - path `/healthz` (pathType **`Exact`**) → Service `portal-health` port `8080`,
- a **default backend** (`spec.defaultBackend`) → Service `portal-default` port `80` for
  requests that match no rule.

> No ingress controller is installed in this cluster: the Ingress object is what is graded.
