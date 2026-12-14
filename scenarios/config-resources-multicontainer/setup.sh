#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-resources-multicontainer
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
    resources:
      requests: {cpu: 100m, memory: 64Mi}
  - name: log-agent
    image: busybox:1.36
    command: ["sh", "-c", "while true; do date; sleep 30; done"]
YAML
kubectl -n $NS wait --for=condition=Ready pod/api --timeout=120s
