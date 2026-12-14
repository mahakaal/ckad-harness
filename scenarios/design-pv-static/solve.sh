#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# PV: cluster-scoped, no namespace
kubectl apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolume
metadata:
  name: design-pv-static-data
spec:
  capacity:
    storage: 200Mi
  accessModes: ["ReadWriteOnce"]
  storageClassName: manual
  persistentVolumeReclaimPolicy: Retain
  hostPath:
    path: /mnt/design-pv-static
    type: DirectoryOrCreate
YAML
# PVC: volumeName pins it to our PV (class must match, request <= capacity)
kubectl -n design-pv-static apply -f - <<'YAML'
apiVersion: v1
kind: PersistentVolumeClaim
metadata:
  name: audit-claim
spec:
  accessModes: ["ReadWriteOnce"]
  storageClassName: manual
  volumeName: design-pv-static-data
  resources:
    requests:
      storage: 100Mi
---
apiVersion: v1
kind: Pod
metadata:
  name: audit-writer
spec:
  containers:
  - name: audit-writer
    image: busybox:1.36
    command: ["sh", "-c", "echo audit-started > /audit/audit.log; sleep 3600"]
    volumeMounts:
    - name: audit
      mountPath: /audit
  volumes:
  - name: audit
    persistentVolumeClaim:
      claimName: audit-claim
YAML
kubectl -n design-pv-static wait --for=condition=Ready pod/audit-writer --timeout=120s
kubectl get pv design-pv-static-data
kubectl -n design-pv-static get pvc audit-claim
