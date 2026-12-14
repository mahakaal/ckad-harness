#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n crash-ns apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: billing
spec:
  replicas: 2
  selector:
    matchLabels: {app: billing}
  template:
    metadata:
      labels: {app: billing}
    spec:
      containers:
      - name: billing
        image: nginx:1.27
        livenessProbe:
          httpGet:
            path: /healthz
            port: 8080
          initialDelaySeconds: 2
          periodSeconds: 3
          failureThreshold: 2
EOF
# wait until the failing probe has restarted a container, so the symptom is visible
for i in $(seq 1 40); do
  r=$(kubectl -n crash-ns get pods -l app=billing -o jsonpath='{.items[*].status.containerStatuses[0].restartCount}' 2>/dev/null | tr ' ' '\n' | sort -n | tail -n 1)
  [ "${r:-0}" -ge 1 ] && break
  sleep 2
done
