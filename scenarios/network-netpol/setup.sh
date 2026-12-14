#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n netpol-ns run frontend --image=busybox:1.36 --labels=app=frontend --command -- sleep 36000
kubectl -n netpol-ns run api --image=nginx:1.27 --labels=app=api --port=80
kubectl -n netpol-ns expose pod api --port=80
kubectl -n netpol-ns run db --image=redis:7-alpine --labels=app=db --port=6379
kubectl -n netpol-ns expose pod db --port=6379
kubectl -n netpol-ns wait --for=condition=Ready pod --all --timeout=120s
