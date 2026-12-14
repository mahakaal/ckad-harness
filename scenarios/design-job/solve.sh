#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n batch-work apply -f - <<'EOF'
apiVersion: batch/v1
kind: Job
metadata:
  name: checksum
spec:
  completions: 4
  parallelism: 2
  backoffLimit: 2
  activeDeadlineSeconds: 120
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sh", "-c", "echo processing chunk; sleep 2"]
EOF
kubectl -n batch-work wait --for=condition=complete job/checksum --timeout=120s
