#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n svc-ns expose deployment echo --name=echo-svc --port=8080 --target-port=80
kubectl -n svc-ns expose deployment echo --name=echo-nodeport --type=NodePort --port=80 --target-port=80
# expose picks a random node port: pin it
kubectl -n svc-ns patch service echo-nodeport --type=json -p '[{"op":"replace","path":"/spec/ports/0/nodePort","value":30080}]'
