#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n bluegreen-ns apply -f - <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app-green
spec:
  replicas: 2
  selector:
    matchLabels: {app: myapp, version: green}
  template:
    metadata:
      labels: {app: myapp, version: green}
    spec:
      containers:
      - name: nginx
        image: nginx:1.26
EOF
wait_deploy bluegreen-ns app-green
# switch traffic, then park blue at 0 replicas
kubectl -n bluegreen-ns patch service app -p '{"spec":{"selector":{"app":"myapp","version":"green"}}}'
kubectl -n bluegreen-ns scale deployment app-blue --replicas=0
