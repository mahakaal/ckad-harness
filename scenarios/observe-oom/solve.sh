#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=observe-oom
# describe shows "Last State: Terminated  Reason: OOMKilled"
pod=$(kubectl -n $NS get pods -l app=cruncher -o jsonpath='{.items[0].metadata.name}')
kubectl -n $NS get pod "$pod" -o jsonpath='{.status.containerStatuses[0].lastState.terminated.reason}'; echo
echo OOMKilled > "$COURSE/reason.txt"

# Raise only the limit; the request stays 64Mi
kubectl -n $NS set resources deployment cruncher -c worker --limits=memory=320Mi
wait_deploy $NS cruncher 180s
kubectl -n $NS get pods
