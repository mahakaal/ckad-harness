#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n ing-ns create ingress shop --class=nginx \
  --rule="shop.ckad.local/*=shop-frontend:80" \
  --rule="shop.ckad.local/api*=shop-api:8080"
