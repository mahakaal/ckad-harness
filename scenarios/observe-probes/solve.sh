#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n probes-ns patch deployment frontend --type=strategic -p '
spec:
  template:
    spec:
      containers:
      - name: nginx
        startupProbe:
          httpGet: {path: /, port: 80}
          periodSeconds: 2
          failureThreshold: 30
        readinessProbe:
          httpGet: {path: /, port: 80}
          initialDelaySeconds: 3
          periodSeconds: 5
        livenessProbe:
          tcpSocket: {port: 80}
          periodSeconds: 10
          failureThreshold: 3
'
wait_deploy probes-ns frontend
