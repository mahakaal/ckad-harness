#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n sidecar-ns apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
spec:
  replicas: 1
  selector:
    matchLabels: {app: orders}
  template:
    metadata:
      labels: {app: orders}
    spec:
      containers:
      - name: app
        image: busybox:1.36
        command: ["sh", "-c", "i=0; while true; do i=$((i+1)); echo \"$(date) order #$i accepted\" >> /var/log/orders/app.log; sleep 2; done"]
        volumeMounts:
        - name: logs
          mountPath: /var/log/orders
      volumes:
      - name: logs
        emptyDir: {}
EOF
