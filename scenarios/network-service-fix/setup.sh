#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n svcfix-ns apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: inventory
spec:
  replicas: 2
  selector:
    matchLabels: {app: inventory, tier: backend}
  template:
    metadata:
      labels: {app: inventory, tier: backend}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27
        ports:
        - containerPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: inventory
spec:
  selector: {app: inventroy, tier: backend}
  ports:
  - port: 80
    targetPort: 8080
EOF
wait_deploy svcfix-ns inventory
