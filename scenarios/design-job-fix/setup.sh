#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Broken: "ech" is not a command, and backoffLimit 0 lets the Job fail on the first error.
kubectl -n design-job-fix apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: db-migrate
  labels: {app: db-migrate}
spec:
  backoffLimit: 0
  template:
    metadata:
      labels: {app: db-migrate}
    spec:
      restartPolicy: Never
      containers:
      - name: migrate
        image: busybox:1.36
        command: ["sh", "-c", "ech schema v42 applied"]
YAML
# let it reach BackoffLimitExceeded so the candidate sees a failed Job
kubectl -n design-job-fix wait --for=condition=Failed job/db-migrate --timeout=90s >/dev/null 2>&1 || true
