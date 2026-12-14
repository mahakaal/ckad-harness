#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Append the adapter to the containers list (editing the file by hand works too).
# The adapter re-renders the whole file every 5 seconds with sed:
#   1765704000|INFO|request served  ->  INFO: request served
cat > "$COURSE/pod.yaml" <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: metrics-app
  namespace: design-adapter
  labels:
    app: metrics-app
spec:
  containers:
  - name: app
    image: busybox:1.36
    command:
    - sh
    - -c
    - |
      while true; do
        echo "$(date +%s)|INFO|request served" >> /var/log/app/app.log
        sleep 1
        echo "$(date +%s)|WARN|slow response" >> /var/log/app/app.log
        sleep 1
      done
    volumeMounts:
    - name: logs
      mountPath: /var/log/app
  - name: adapter
    image: busybox:1.36
    command:
    - sh
    - -c
    - |
      while true; do
        if [ -f /logs/app.log ]; then
          sed -E 's/^[0-9]+\|([A-Z]+)\|(.*)$/\1: \2/' /logs/app.log > /logs/formatted.tmp
          mv /logs/formatted.tmp /logs/formatted.log
        fi
        sleep 5
      done
    volumeMounts:
    - name: logs
      mountPath: /logs
  volumes:
  - name: logs
    emptyDir: {}
YAML
kubectl apply -f "$COURSE/pod.yaml"
kubectl -n design-adapter wait --for=condition=Ready pod/metrics-app --timeout=120s
sleep 8   # give the adapter one round
kubectl -n design-adapter exec metrics-app -c adapter -- head -n 4 /logs/formatted.log
