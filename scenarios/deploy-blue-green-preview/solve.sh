#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-blue-green-preview

# 1. Green Deployment next to blue
kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web-green
  namespace: deploy-blue-green-preview
spec:
  replicas: 3
  selector:
    matchLabels: {app: web, version: green}
  template:
    metadata:
      labels: {app: web, version: green}
    spec:
      containers:
      - name: web
        image: nginx:1.27
        ports:
        - containerPort: 80
YAML

# 2. Preview Service: expose takes the selector from the Deployment (app=web,version=green)
kubectl -n $NS expose deployment web-green --name=web-preview --port=80 --target-port=80
wait_deploy $NS web-green

# 3. Go-live: point the main Service at green
kubectl -n $NS patch service web -p '{"spec":{"selector":{"app":"web","version":"green"}}}'
kubectl -n $NS get endpointslices -o wide
