#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-secret-envfrom
# 1. Generic secret: key "password" from the file, "username" from a literal
kubectl -n $NS create secret generic db-creds \
  --from-file=password="$COURSE/db-password.txt" --from-literal=username=app_user

# 2. Registry credentials (type kubernetes.io/dockerconfigjson)
kubectl -n $NS create secret docker-registry regcred \
  --docker-server=registry.ckad.local:5000 --docker-username=ckad --docker-password=pull-me-42

# 3. Pod: envFrom in one container, a projected subset of keys in the other
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: secret-app
spec:
  imagePullSecrets:
  - name: regcred
  containers:
  - name: env
    image: busybox:1.36
    command: ["sleep", "3600"]
    envFrom:
    - secretRef:
        name: db-creds
  - name: files
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: creds
      mountPath: /etc/creds
      readOnly: true
  volumes:
  - name: creds
    secret:
      secretName: db-creds
      defaultMode: 0400        # octal in YAML = 256 decimal in JSON
      items:
      - key: password
        path: db/password
YAML
kubectl -n $NS wait --for=condition=Ready pod/secret-app --timeout=120s
