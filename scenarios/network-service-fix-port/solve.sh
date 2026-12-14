#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=network-service-fix-port

# Diagnosis:
#   kubectl -n $NS get pods --show-labels   -> payments pods also carry app=shop
#   kubectl -n $NS get endpointslice -l kubernetes.io/service-name=orders -o wide
#   -> 3 endpoints on port 80, but the containers listen on 8080 (port name "http")
# Fix: narrow the selector with tier=orders and target the named port "http" (8080).
kubectl -n $NS patch service orders --type=merge -p '
spec:
  selector:
    app: shop
    tier: orders
  ports:
  - name: web
    port: 80
    protocol: TCP
    targetPort: http
'
kubectl -n $NS get endpointslice -l kubernetes.io/service-name=orders -o wide
