#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n ing-ns create deployment shop-frontend --image=nginx:1.27
kubectl -n ing-ns expose deployment shop-frontend --port=80
kubectl -n ing-ns create deployment shop-api --image=nginx:1.27
kubectl -n ing-ns expose deployment shop-api --port=8080 --target-port=80
