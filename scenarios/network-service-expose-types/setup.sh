#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n network-service-expose-types create deployment web --image=nginx:1.27 --replicas=2 --port=80
kubectl -n network-service-expose-types expose deployment web --name=web-legacy --port=8080 --target-port=80
# Remember the original Service UID to detect a delete + recreate
kubectl -n network-service-expose-types get svc web-legacy -o jsonpath='{.metadata.uid}' > "$COURSE/.web-legacy-uid"
wait_deploy network-service-expose-types web
