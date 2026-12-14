#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n secret-ns create secret generic db-credentials --from-literal=user=admin --from-literal='password=S3cr3t!'
kubectl -n secret-ns apply -f - <<'EOF'
apiVersion: v1
kind: Pod
metadata:
  name: db-client
spec:
  containers:
  - name: client
    image: busybox:1.36
    command: ["sleep", "3600"]
    env:
    - name: DB_USER
      valueFrom:
        secretKeyRef: {name: db-credentials, key: user}
    - name: DB_PASSWORD
      valueFrom:
        secretKeyRef: {name: db-credentials, key: password}
    volumeMounts:
    - name: creds
      mountPath: /etc/db-credentials
      readOnly: true
  volumes:
  - name: creds
    secret:
      secretName: db-credentials
EOF
kubectl -n secret-ns get secret api-token -o jsonpath='{.data.token}' | base64 -d > "$COURSE/token.txt"
kubectl -n secret-ns wait --for=condition=Ready pod/db-client --timeout=90s
