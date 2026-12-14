#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# kubectl describe netpol backend-ingress: allowed from pods with role=api-client AND env=prod
kubectl -n np-labels-ns label pod client role=api-client env=prod
