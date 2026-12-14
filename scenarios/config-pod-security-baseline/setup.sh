#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-pod-security-baseline
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: legacy-agent
spec:
  containers:
  - name: agent
    image: busybox:1.36
    command: ["sleep", "36000"]
    securityContext:
      privileged: true
---
apiVersion: v1
kind: Pod
metadata:
  name: cache
spec:
  containers:
  - name: redis
    image: redis:7-alpine
YAML
kubectl -n $NS wait --for=condition=Ready pod --all --timeout=120s
