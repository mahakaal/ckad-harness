#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Diagnose: the Job is Failed (BackoffLimitExceeded), the log says "sh: ech: not found"
kubectl -n design-job-fix describe job db-migrate | grep -i -E 'backoff|failed' || true
kubectl -n design-job-fix logs -l job-name=db-migrate --tail=5 || true

# The pod template is immutable: delete and create again with the fixes
kubectl -n design-job-fix delete job db-migrate --wait=true
kubectl -n design-job-fix apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: db-migrate
  labels: {app: db-migrate}
spec:
  backoffLimit: 2
  ttlSecondsAfterFinished: 600
  template:
    metadata:
      labels: {app: db-migrate}
    spec:
      restartPolicy: Never
      containers:
      - name: migrate
        image: busybox:1.36
        command: ["sh", "-c", "echo schema v42 applied"]
YAML
kubectl -n design-job-fix wait --for=condition=complete job/db-migrate --timeout=120s
