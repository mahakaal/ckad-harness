#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-configmap-envfrom
# --from-env-file creates one key per KEY=VALUE line (comments are ignored)
kubectl -n $NS create configmap app-settings --from-env-file="$COURSE/app.env"

# envFrom with a prefix: every key becomes APP_<KEY>
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: envpod
spec:
  containers:
  - name: envpod
    image: busybox:1.36
    command: ["sleep", "3600"]
    envFrom:
    - prefix: APP_
      configMapRef:
        name: app-settings
YAML
kubectl -n $NS wait --for=condition=Ready pod/envpod --timeout=120s
kubectl -n $NS exec envpod -- env | grep APP_
