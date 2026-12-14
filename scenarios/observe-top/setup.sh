#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=observe-top
# alpha:   busy loop (~250m CPU, ~0 memory)
# bravo:   holds ~150Mi in a pipe buffer (tail waits for EOF that never comes)
# charlie: nginx, idle
# delta:   holds ~60Mi
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata: {name: alpha, labels: {app: batch}}
spec:
  containers:
  - name: main
    image: busybox:1.36
    command: ["sh", "-c", "while true; do :; done"]
    resources: {requests: {cpu: 50m, memory: 16Mi}, limits: {cpu: 250m, memory: 64Mi}}
---
apiVersion: v1
kind: Pod
metadata: {name: bravo, labels: {app: batch}}
spec:
  containers:
  - name: main
    image: busybox:1.36
    command: ["sh", "-c", "(head -c 150m /dev/zero; sleep 86400) | tail"]
    resources: {requests: {cpu: 10m, memory: 200Mi}, limits: {memory: 256Mi}}
---
apiVersion: v1
kind: Pod
metadata: {name: charlie, labels: {app: web}}
spec:
  containers:
  - name: main
    image: nginx:1.27
---
apiVersion: v1
kind: Pod
metadata: {name: delta, labels: {app: batch}}
spec:
  containers:
  - name: main
    image: busybox:1.36
    command: ["sh", "-c", "(head -c 60m /dev/zero; sleep 86400) | tail"]
    resources: {requests: {cpu: 10m, memory: 96Mi}, limits: {memory: 128Mi}}
YAML
kubectl -n $NS wait --for=condition=Ready pod --all --timeout=120s >/dev/null

# Wait (up to ~150s) until metrics-server reports all 4 pods with the expected shape.
for i in $(seq 1 30); do
  out=$(kubectl -n $NS top pods --no-headers 2>/dev/null || true)
  if [ "$(printf '%s\n' "$out" | grep -c .)" -ge 4 ] \
     && printf '%s\n' "$out" | awk '$1=="alpha" && $2+0 >= 100 {f=1} END {exit !f}' \
     && printf '%s\n' "$out" | awk '$1=="bravo" && $3+0 >= 100 {f=1} END {exit !f}'; then
    break
  fi
  sleep 5
done
kubectl -n $NS top pods
