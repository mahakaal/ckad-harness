#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=observe-debug-ephemeral
# Interactively you would run:
#   kubectl -n observe-debug-ephemeral debug -it legacy-app --image=busybox:1.36 --target=app -c debugger
#   / # ps                                   # PID 1 is "nginx: master process ..."
#   / # cat /proc/1/root/etc/app/build-id    # the target's filesystem via /proc
# Non-interactive variant: the debug container runs a command, then read its logs.
kubectl -n $NS debug legacy-app --image=busybox:1.36 --target=app -c debugger -- \
  sh -c 'cat /proc/1/root/etc/app/build-id; cat /proc/1/comm; ps'

# wait until the ephemeral container has finished
for i in $(seq 1 60); do
  state=$(kubectl -n $NS get pod legacy-app -o jsonpath='{.status.ephemeralContainerStatuses[?(@.name=="debugger")].state.terminated.reason}')
  [ -n "$state" ] && break
  sleep 2
done
kubectl -n $NS logs legacy-app -c debugger
kubectl -n $NS logs legacy-app -c debugger | sed -n 1p > "$COURSE/build-id.txt"
kubectl -n $NS logs legacy-app -c debugger | sed -n 2p > "$COURSE/process.txt"   # nginx
cat "$COURSE/build-id.txt" "$COURSE/process.txt"
