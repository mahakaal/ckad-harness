#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Diagnose: no ready endpoints, the pod events say "Readiness probe failed ... :8080/healthz"
kubectl -n observe-readiness-fix get endpointslices -l kubernetes.io/service-name=inventory
kubectl -n observe-readiness-fix describe pods -l app=inventory | grep -i readiness || true

# Point the probe at the real health page and port
kubectl -n observe-readiness-fix patch deployment inventory --type=json -p '[
  {"op": "replace", "path": "/spec/template/spec/containers/0/readinessProbe/httpGet/path", "value": "/index.html"},
  {"op": "replace", "path": "/spec/template/spec/containers/0/readinessProbe/httpGet/port", "value": 80}
]'
wait_deploy observe-readiness-fix inventory 180s
kubectl -n observe-readiness-fix get endpointslices -l kubernetes.io/service-name=inventory
