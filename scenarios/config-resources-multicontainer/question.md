# Make a Pod QoS Guaranteed

Pod `api` in namespace `config-resources-multicontainer` has two containers, `app`
(nginx) and `log-agent` (busybox). Its QoS class is currently `Burstable`.

Recreate the Pod `api` (same name, same containers, images and commands) so that it gets
QoS class **Guaranteed**, with exactly these values:

| container | cpu request / limit | memory request / limit |
|---|---|---|
| `app` | `250m` / `250m` | `128Mi` / `128Mi` |
| `log-agent` | `50m` / `50m` | `32Mi` / `32Mi` |

Both containers must be running.
