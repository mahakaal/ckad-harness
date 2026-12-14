#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Single quotes in the heredoc keep $JOB_COMPLETION_INDEX for the pod's shell.
kubectl -n design-job-indexed apply -f - <<'YAML'
apiVersion: batch/v1
kind: Job
metadata:
  name: shard-processor
spec:
  completionMode: Indexed
  completions: 3
  parallelism: 3
  backoffLimit: 2
  template:
    spec:
      restartPolicy: Never
      containers:
      - name: worker
        image: busybox:1.36
        command: ["sh", "-c", "echo \"processing shard $JOB_COMPLETION_INDEX\""]
YAML
kubectl -n design-job-indexed wait --for=condition=complete job/shard-processor --timeout=120s
# every index has its own pod and log line
kubectl -n design-job-indexed logs -l job-name=shard-processor --prefix
