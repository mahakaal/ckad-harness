#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n deploy-hpa create deployment frontend --image=nginx:1.27 --replicas=2
kubectl -n deploy-hpa patch deployment frontend --type=json \
  -p '[{"op":"replace","path":"/spec/template/spec/containers/0/name","value":"web"}]'
wait_deploy deploy-hpa frontend
