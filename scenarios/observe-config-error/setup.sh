#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n cfgerr-ns apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: notifier
spec:
  replicas: 1
  selector:
    matchLabels: {app: notifier}
  template:
    metadata:
      labels: {app: notifier}
    spec:
      containers:
      - name: notifier
        image: busybox:1.36
        command: ["sh", "-c", "echo sending via $SMTP_HOST:$SMTP_PORT; sleep 3600"]
        env:
        - name: SMTP_HOST
          valueFrom:
            configMapKeyRef: {name: notifier-config, key: SMTP_HOST}
        - name: SMTP_PORT
          valueFrom:
            configMapKeyRef: {name: notifier-config, key: SMTP_PORT}
EOF
