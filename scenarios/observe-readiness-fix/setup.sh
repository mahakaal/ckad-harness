#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n observe-readiness-fix apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: inventory
spec:
  replicas: 3
  selector:
    matchLabels: {app: inventory}
  template:
    metadata:
      labels: {app: inventory}
    spec:
      containers:
      - name: web
        image: nginx:1.27
        ports:
        - containerPort: 80
        readinessProbe:
          httpGet:
            path: /healthz
            port: 8080
          periodSeconds: 5
          failureThreshold: 2
---
apiVersion: v1
kind: Service
metadata:
  name: inventory
spec:
  selector: {app: inventory}
  ports:
  - port: 80
    targetPort: 80
YAML
# wait until the 3 pods run (they never turn ready: the probe is wrong)
for i in $(seq 1 60); do
  n=$(kubectl -n observe-readiness-fix get pods -l app=inventory --field-selector=status.phase=Running -o name 2>/dev/null | wc -l)
  [ "$n" -ge 3 ] && break
  sleep 2
done
