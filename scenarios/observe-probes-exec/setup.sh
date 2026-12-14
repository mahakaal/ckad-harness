#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n observe-probes-exec apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout
spec:
  replicas: 2
  selector:
    matchLabels: {app: checkout}
  template:
    metadata:
      labels: {app: checkout}
    spec:
      containers:
      - name: app
        image: nginx:1.27
        command: ["sh", "-c", "(sleep 10; touch /tmp/ready) & exec nginx -g 'daemon off;'"]
        ports:
        - containerPort: 80
YAML
wait_deploy observe-probes-exec checkout
