#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Add both probes next to image: in container "app" (kubectl edit works too).
kubectl -n observe-probes-exec patch deployment checkout --type=strategic -p '
spec:
  template:
    spec:
      containers:
      - name: app
        readinessProbe:
          exec:
            command: ["cat", "/tmp/ready"]
          initialDelaySeconds: 5
          periodSeconds: 3
        livenessProbe:
          httpGet:
            path: /
            port: 80
          initialDelaySeconds: 15
          periodSeconds: 10
          failureThreshold: 4
'
# The new pods only turn ready once /tmp/ready exists (~10s)
wait_deploy observe-probes-exec checkout 180s
kubectl -n observe-probes-exec get pods
