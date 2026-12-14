#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Native sidecars are init containers with restartPolicy: Always (K8s >= 1.29)
kubectl -n sidecar-ns patch deployment orders --type=json -p '[
  {"op": "add", "path": "/spec/template/spec/initContainers", "value": [{
    "name": "log-forwarder",
    "image": "busybox:1.36",
    "restartPolicy": "Always",
    "command": ["tail", "-F", "/var/log/orders/app.log"],
    "volumeMounts": [{"name": "logs", "mountPath": "/var/log/orders"}]
  }]}
]'
wait_deploy sidecar-ns orders
