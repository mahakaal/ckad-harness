#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n design-sidecar-classic apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reporter
spec:
  replicas: 1
  selector:
    matchLabels: {app: reporter}
  template:
    metadata:
      labels: {app: reporter}
    spec:
      containers:
      - name: generator
        image: busybox:1.36
        command: ["sh", "-c", "while true; do echo \"<h1>daily report generated $(date)</h1>\" > /out/index.html; sleep 5; done"]
        volumeMounts:
        - name: reports
          mountPath: /out
      volumes:
      - name: reports
        emptyDir: {}
YAML
wait_deploy design-sidecar-classic reporter
