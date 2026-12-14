#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=network-netpol-egress

kubectl -n $NS run client --image=busybox:1.36 --labels=app=client --command -- sleep 36000
kubectl -n $NS create deployment db --image=redis:7-alpine --port=6379
kubectl -n $NS expose deployment db --port=6379
kubectl -n $NS create deployment web --image=nginx:1.27 --port=80
kubectl -n $NS expose deployment web --port=80
kubectl -n $NS wait --for=condition=Ready pod/client --timeout=120s >/dev/null
wait_deploy $NS db
wait_deploy $NS web
