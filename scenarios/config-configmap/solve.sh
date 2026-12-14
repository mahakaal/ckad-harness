#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n cm-ns create configmap app-settings \
  --from-literal=LOG_LEVEL=debug --from-literal=FEATURE_X=on \
  --from-file=app.properties="$COURSE/app.properties"
kubectl -n cm-ns apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: settings-pod
spec:
  containers:
  - name: app
    image: busybox:1.36
    command: ["sleep", "3600"]
    env:
    - name: LOG_LEVEL
      valueFrom:
        configMapKeyRef: {name: app-settings, key: LOG_LEVEL}
    - name: FEATURE_X
      valueFrom:
        configMapKeyRef: {name: app-settings, key: FEATURE_X}
    volumeMounts:
    - name: settings
      mountPath: /etc/app
  volumes:
  - name: settings
    configMap:
      name: app-settings
      items:
      - key: app.properties
        path: app.properties
EOF
kubectl -n cm-ns wait --for=condition=Ready pod/settings-pod --timeout=90s
