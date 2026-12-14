#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=design-sidecar-classic
# 1. append the sidecar to spec.template.spec.containers (kubectl edit works as well)
kubectl -n $NS patch deployment reporter --type=json -p '[
  {"op": "add", "path": "/spec/template/spec/containers/-", "value": {
    "name": "server",
    "image": "nginx:1.27",
    "ports": [{"containerPort": 80}],
    "volumeMounts": [{"name": "reports", "mountPath": "/usr/share/nginx/html", "readOnly": true}]
  }}
]'
wait_deploy $NS reporter 180s
# 3. Service on port 80
kubectl -n $NS expose deployment reporter --port=80 --target-port=80
# test: the page comes from the generator through the shared volume
kubectl -n $NS run t-$RANDOM --rm -i --restart=Never --image=busybox:1.36 -- wget -qO- -T 5 http://reporter || true
