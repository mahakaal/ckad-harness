#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n rollback-ns create deployment shop --image=nginx:1.25 --replicas=3
kubectl -n rollback-ns annotate deployment shop kubernetes.io/change-cause="initial release nginx:1.25"
wait_deploy rollback-ns shop
kubectl -n rollback-ns set image deployment/shop nginx=nginx:1.26
kubectl -n rollback-ns annotate deployment shop kubernetes.io/change-cause="upgrade nginx:1.26" --overwrite
wait_deploy rollback-ns shop
kubectl -n rollback-ns set image deployment/shop nginx=nginx:1.99-ckad-broken
kubectl -n rollback-ns annotate deployment shop kubernetes.io/change-cause="upgrade nginx:1.99" --overwrite
