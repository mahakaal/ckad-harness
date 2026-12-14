#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# A random build-id is generated at start-up, so it cannot be guessed.
kubectl -n observe-debug-ephemeral apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: legacy-app
  labels: {app: legacy-app}
spec:
  containers:
  - name: app
    image: nginx:1.27
    command: ["sh", "-c", "mkdir -p /etc/app && head -c 32 /dev/urandom | md5sum | cut -c1-16 > /etc/app/build-id && exec nginx -g 'daemon off;'"]
YAML
wait_pods observe-debug-ephemeral app=legacy-app
