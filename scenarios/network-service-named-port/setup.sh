#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n network-service-named-port apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: metrics-app
  labels: {app: metrics-app}
spec:
  replicas: 2
  selector:
    matchLabels: {app: metrics-app}
  template:
    metadata:
      labels: {app: metrics-app}
    spec:
      containers:
      - name: web
        image: nginx:1.27
        ports:
        - name: http
          containerPort: 80
      - name: exporter
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo 'app_requests_total 42' > /www/index.html && exec httpd -f -p 9100 -h /www"]
        ports:
        - name: metrics
          containerPort: 9100
YAML
wait_deploy network-service-named-port metrics-app
