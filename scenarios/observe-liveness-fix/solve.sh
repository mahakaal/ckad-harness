#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# kubectl describe pod shows: "Liveness probe failed: ... connect: connection refused" on 8080
kubectl -n crash-ns patch deployment billing --type=json -p '[
  {"op": "replace", "path": "/spec/template/spec/containers/0/livenessProbe/httpGet/path", "value": "/"},
  {"op": "replace", "path": "/spec/template/spec/containers/0/livenessProbe/httpGet/port", "value": 80}
]'
wait_deploy crash-ns billing 180s
