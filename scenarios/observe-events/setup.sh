#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n observe-events apply -f - <<'YAML'
apiVersion: v1
kind: Secret
metadata:
  name: reporter-config
stringData:
  mode: daily
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: reporter
spec:
  replicas: 1
  selector:
    matchLabels: {app: reporter}
  template:
    metadata:
      labels: {app: reporter}
    spec:
      containers:
      - name: reporter
        image: busybox:1.36
        command: ["sh", "-c", "echo token loaded: $(cat /etc/reporter/creds/api-token | wc -c) bytes; exec sleep 86400"]
        volumeMounts:
        - name: config
          mountPath: /etc/reporter/config
        - name: creds
          mountPath: /etc/reporter/creds
          readOnly: true
      volumes:
      - name: config
        secret:
          secretName: reporter-config
      - name: creds
        secret:
          secretName: reporter-api-credentials
YAML
# let the kubelet record the FailedMount warning
for i in $(seq 1 30); do
  kubectl -n observe-events get events --field-selector reason=FailedMount -o name 2>/dev/null | grep -q . && break
  sleep 2
done
