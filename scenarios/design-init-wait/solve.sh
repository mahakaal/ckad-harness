#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=design-init-wait
# The init containers loop on "nslookup cache-svc..." and "nc -z cache-svc 6379"
kubectl -n $NS logs api -c wait-dns --tail=3 || true
# A Service with both labels in the selector (expose would copy them from pod/cache too)
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: cache-svc
spec:
  type: ClusterIP
  selector:
    app: cache
    tier: backend
  ports:
  - port: 6379
    targetPort: 6379
YAML
# the init containers poll every 2 seconds; api starts afterwards
kubectl -n $NS wait --for=condition=Ready pod/api --timeout=120s
