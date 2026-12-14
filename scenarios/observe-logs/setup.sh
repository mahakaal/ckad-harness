#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

for p in worker-a worker-b worker-c; do
  if [ "$p" = worker-b ]; then
    cmd='echo "INFO starting payment sync"; sleep 1; echo "ERROR [payments] connection to db:5432 refused (code=E4711)"; exit 1'
  else
    cmd='while true; do echo "INFO $(hostname) heartbeat"; sleep 5; done'
  fi
  kubectl -n logs-ns run "$p" --image=busybox:1.36 --labels=app=worker -- sh -c "$cmd"
done
# give worker-b time to crash at least once
sleep 10
