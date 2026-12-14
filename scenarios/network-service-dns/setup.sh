#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n network-service-dns-backend create deployment catalog --image=nginx:1.27 --replicas=2 --port=80
kubectl -n network-service-dns-backend expose deployment catalog --port=80 --target-port=80
wait_deploy network-service-dns-backend catalog
