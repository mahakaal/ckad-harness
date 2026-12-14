# Limit object counts with a ResourceQuota

In namespace `config-quota-objects`:

1. Create a ResourceQuota named `object-limits` with these hard limits:

   | resource | limit |
   |---|---|
   | `configmaps` | 4 |
   | `secrets` | 2 |
   | `services` | 2 |
   | `persistentvolumeclaims` | 1 |
   | `services.nodeports` | 0 |

2. Create, in this namespace:
   - ConfigMap `app-config` with key `env=prod`
   - Secret (generic) `app-secret` with key `token=abc123`
   - Service `web` of type **ClusterIP**, port `80` to target port `80`
3. Try to create a Service `web-np` of type **NodePort** (port `80`). It must be rejected by
   the quota. Write the error message you get to
   `/opt/course/config-quota-objects/nodeport-error.txt`.

No NodePort Service may exist in the namespace at the end.
