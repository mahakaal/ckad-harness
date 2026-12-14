#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# kubectl get endpointslices: none -> the selector has a typo; then the targetPort is wrong
kubectl -n svcfix-ns patch service inventory --type=merge -p '{"spec":{"selector":{"app":"inventory","tier":"backend"},"ports":[{"port":80,"targetPort":80}]}}'
