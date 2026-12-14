#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=network-netpol-namespace

kubectl label namespace network-netpol-namespace-dev team=dev --overwrite
kubectl -n $NS create deployment api --image=nginx:1.27 --replicas=2 --port=80
kubectl -n $NS expose deployment api --port=80
# Existing workloads in the other namespaces
kubectl -n network-netpol-namespace-monitoring run prometheus --image=busybox:1.36 --labels=role=scraper --command -- sleep 36000
kubectl -n network-netpol-namespace-dev run debug --image=busybox:1.36 --labels=role=scraper --command -- sleep 36000
wait_deploy $NS api
