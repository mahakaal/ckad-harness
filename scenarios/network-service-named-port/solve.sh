#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Look up the container port names first:
#   kubectl -n network-service-named-port get deploy metrics-app \
#     -o jsonpath='{.spec.template.spec.containers[*].ports}'
# `kubectl expose` only creates one port with a numeric targetPort, so write YAML.
kubectl -n network-service-named-port apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: metrics-app
spec:
  type: ClusterIP
  selector:
    app: metrics-app
  ports:
  - name: web
    port: 8080
    protocol: TCP
    targetPort: http      # container port NAME
  - name: prom
    port: 9100
    protocol: TCP
    targetPort: metrics   # container port NAME
YAML

# Verify both ports answer
kubectl -n network-service-named-port get endpointslice -l kubernetes.io/service-name=metrics-app
