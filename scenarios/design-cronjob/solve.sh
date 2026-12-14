#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n cron-work apply -f - <<'EOF'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: report
spec:
  schedule: "*/30 * * * *"
  concurrencyPolicy: Forbid
  successfulJobsHistoryLimit: 3
  failedJobsHistoryLimit: 1
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: report
            image: busybox:1.36
            command: ["date"]
EOF
# A Job created --from a CronJob is owned by it and carries its template
kubectl -n cron-work create job report-now --from=cronjob/report
kubectl -n cron-work wait --for=condition=complete job/report-now --timeout=90s
