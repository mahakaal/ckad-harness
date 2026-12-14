#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-configmap-update
# 1. Change the value (merge patch keeps the other keys)
kubectl -n $NS patch configmap web-config --type=merge -p '{"data":{"color":"green"}}'

# 2. Env vars are only read at container start: restart the pods
kubectl -n $NS rollout restart deployment/web
wait_deploy $NS web 180s

# 3. Immutable ConfigMap: generate YAML and add immutable: true
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: web-release
immutable: true
data:
  version: "2.4.0"
YAML
