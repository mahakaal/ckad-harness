#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=network-service-expose-types

# 1. ClusterIP (the default type)
kubectl -n $NS expose deployment web --name=web-internal --port=8081 --target-port=80

# 2. NodePort with a fixed nodePort: expose cannot set it, so write YAML
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: web-nodeport
spec:
  type: NodePort
  selector:
    app: web
  ports:
  - port: 80
    targetPort: 80
    nodePort: 31481
YAML

# 3. Change the type in place; port/targetPort are kept, a nodePort is allocated
kubectl -n $NS patch service web-legacy -p '{"spec":{"type":"NodePort"}}'

kubectl -n $NS get svc
# Wait until the new Services have endpoints
for s in web-internal web-nodeport web-legacy; do
  for i in $(seq 1 60); do kubectl -n $NS get endpointslice -l kubernetes.io/service-name=$s -o jsonpath='{.items[*].endpoints[*].addresses[0]}' | grep -q . && break; sleep 1; done
done
