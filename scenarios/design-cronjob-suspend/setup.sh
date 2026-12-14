#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n design-cronjob-suspend apply -f - <<'YAML'
apiVersion: batch/v1
kind: CronJob
metadata:
  name: log-rotate
spec:
  schedule: "*/1 * * * *"
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: rotate
            image: busybox:1.36
            command: ["sh", "-c", "echo rotating logs; sleep 5"]
YAML
# a Job created manually from the CronJob, so there is something to delete right away
kubectl -n design-cronjob-suspend create job log-rotate-manual --from=cronjob/log-rotate
