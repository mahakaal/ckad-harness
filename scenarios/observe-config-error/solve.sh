#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# describe pod: configmap "notifier-config" not found
kubectl -n cfgerr-ns create configmap notifier-config --from-literal=SMTP_HOST=smtp.example.com --from-literal=SMTP_PORT=587
wait_deploy cfgerr-ns notifier 120s
