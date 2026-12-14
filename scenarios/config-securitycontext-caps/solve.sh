#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-securitycontext-caps
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: net-tools
spec:
  securityContext:          # pod level: default for all containers
    runAsUser: 1000
    runAsGroup: 3000
  containers:
  - name: app               # inherits uid 1000
    image: busybox:1.36
    command: ["sleep", "3600"]
  - name: admin
    image: busybox:1.36
    command: ["sleep", "3600"]
    securityContext:        # container level wins over pod level
      runAsUser: 2000
      privileged: false
      allowPrivilegeEscalation: false
      capabilities:
        drop: ["ALL"]
        add: ["NET_ADMIN", "SYS_TIME"]
YAML
kubectl -n $NS wait --for=condition=Ready pod/net-tools --timeout=120s
