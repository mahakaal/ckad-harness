#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-resources-multicontainer
# The QoS class of a pod cannot change in place: export, edit, recreate
kubectl -n $NS get pod api -o yaml > "$COURSE/api-backup.yaml"   # keep a backup
kubectl -n $NS delete pod api --wait=true
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: api
  labels: {app: api}
spec:
  containers:
  - name: app
    image: nginx:1.27
    resources:                       # requests == limits for cpu and memory
      requests: {cpu: 250m, memory: 128Mi}
      limits:   {cpu: 250m, memory: 128Mi}
  - name: log-agent
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date; sleep 30; done"]
    resources:
      requests: {cpu: 50m, memory: 32Mi}
      limits:   {cpu: 50m, memory: 32Mi}
YAML
kubectl -n $NS wait --for=condition=Ready pod/api --timeout=120s
kubectl -n $NS get pod api -o jsonpath='{.status.qosClass}{"\n"}'
