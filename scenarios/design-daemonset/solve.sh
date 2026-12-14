#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n agents apply -f - <<'EOF'
apiVersion: apps/v1
kind: DaemonSet
metadata:
  name: node-monitor
spec:
  selector:
    matchLabels: {app: node-monitor}
  template:
    metadata:
      labels: {app: node-monitor}
    spec:
      # the control-plane node is tainted NoSchedule: tolerate it
      tolerations:
      - key: node-role.kubernetes.io/control-plane
        operator: Exists
        effect: NoSchedule
      containers:
      - name: monitor
        image: busybox:1.36
        command: ["sh", "-c", "sleep infinity"]
        resources:
          requests:
            cpu: 10m
            memory: 16Mi
EOF
kubectl -n agents rollout status ds/node-monitor --timeout=120s
