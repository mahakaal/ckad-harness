#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n storage-ns apply -f - <<'EOF'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: app-data
spec:
  accessModes: ["ReadWriteOnce"]
  storageClassName: standard
  resources:
    requests:
      storage: 50Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: data-writer
spec:
  containers:
  - name: data-writer
    image: busybox:1.36
    command: ["sh", "-c", "date > /data/started.txt; sleep 3600"]
    volumeMounts:
    - name: data
      mountPath: /data
  volumes:
  - name: data
    persistentVolumeClaim:
      claimName: app-data
EOF
# StorageClass "standard" binds on first consumer: the PVC binds once the Pod is scheduled
kubectl -n storage-ns wait --for=condition=Ready pod/data-writer --timeout=120s
