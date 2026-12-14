#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl label namespace psa-ns pod-security.kubernetes.io/enforce=restricted --overwrite
cat > "$COURSE/pod.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: secure-app
  namespace: psa-ns
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sleep", "3600"]
    securityContext:
      privileged: true
EOF
