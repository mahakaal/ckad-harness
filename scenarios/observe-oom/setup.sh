#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n observe-oom apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: cruncher
spec:
  replicas: 1
  selector:
    matchLabels: {app: cruncher}
  template:
    metadata:
      labels: {app: cruncher}
    spec:
      containers:
      - name: worker
        image: busybox:1.36
        # loads ~200Mi into memory and keeps it
        command: ["sh", "-c", "(head -c 200m /dev/zero; sleep 86400) | tail"]
        resources:
          requests:
            memory: 64Mi
          limits:
            memory: 128Mi
YAML
# wait until the container has been OOM-killed at least once
for i in $(seq 1 30); do
  [ "$(kubectl -n observe-oom get pods -l app=cruncher -o jsonpath='{.items[0].status.containerStatuses[0].restartCount}' 2>/dev/null)" -ge 1 ] 2>/dev/null && break
  sleep 2
done
