#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# restricted requires: no privileged, runAsNonRoot, allowPrivilegeEscalation=false,
# capabilities drop ALL and a RuntimeDefault (or Localhost) seccomp profile
cat > "$COURSE/pod.yaml" <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: secure-app
  namespace: psa-ns
spec:
  securityContext:
    runAsNonRoot: true
    runAsUser: 1000
    seccompProfile:
      type: RuntimeDefault
  containers:
  - name: app
    image: busybox:1.36
    command: ["sleep", "3600"]
    securityContext:
      allowPrivilegeEscalation: false
      capabilities:
        drop: ["ALL"]
EOF
kubectl apply -f "$COURSE/pod.yaml"
kubectl -n psa-ns wait --for=condition=Ready pod/secure-app --timeout=90s
