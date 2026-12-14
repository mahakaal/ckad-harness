#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n observe-crashloop apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: status-page
spec:
  replicas: 2
  selector:
    matchLabels: {app: status-page}
  template:
    metadata:
      labels: {app: status-page}
    spec:
      containers:
      - name: httpd
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /var/www && echo 'status: all systems operational' > /var/www/index.html && exec httpd -f -p 8080 -H /var/www"]
        ports:
        - containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: status-page
spec:
  selector: {app: status-page}
  ports:
  - port: 80
    targetPort: 8080
YAML
# let the pods crash at least once
sleep 8
