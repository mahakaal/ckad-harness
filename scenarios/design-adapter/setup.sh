#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

mkdir -p "$COURSE"
cat > "$COURSE/pod.yaml" <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: metrics-app
  namespace: design-adapter
  labels:
    app: metrics-app
spec:
  containers:
  - name: app
    image: busybox:1.36
    command:
    - sh
    - -c
    - |
      while true; do
        echo "$(date +%s)|INFO|request served" >> /var/log/app/app.log
        sleep 1
        echo "$(date +%s)|WARN|slow response" >> /var/log/app/app.log
        sleep 1
      done
    volumeMounts:
    - name: logs
      mountPath: /var/log/app
  volumes:
  - name: logs
    emptyDir: {}
YAML
