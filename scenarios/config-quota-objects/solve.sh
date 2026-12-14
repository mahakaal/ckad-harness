#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-quota-objects
# 1. Object-count quota
kubectl -n $NS create quota object-limits \
  --hard=configmaps=4,secrets=2,services=2,persistentvolumeclaims=1,services.nodeports=0
kubectl -n $NS describe quota object-limits

# 2. Objects within the quota
kubectl -n $NS create configmap app-config --from-literal=env=prod
kubectl -n $NS create secret generic app-secret --from-literal=token=abc123
kubectl -n $NS create service clusterip web --tcp=80:80

# 3. A NodePort service exceeds services.nodeports=0: keep the error (stderr)
kubectl -n $NS create service nodeport web-np --tcp=80:80 2> "$COURSE/nodeport-error.txt" || true
cat "$COURSE/nodeport-error.txt"
