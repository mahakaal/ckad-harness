#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-configmap-update
kubectl -n $NS create configmap web-config --from-literal=color=blue --from-literal=mode=dev
kubectl -n $NS apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
spec:
  replicas: 2
  selector:
    matchLabels: {app: web}
  template:
    metadata:
      labels: {app: web}
    spec:
      containers:
      - name: nginx
        image: nginx:1.27
        env:
        - name: COLOR
          valueFrom:
            configMapKeyRef: {name: web-config, key: color}
        volumeMounts:
        - name: config
          mountPath: /etc/web
      volumes:
      - name: config
        configMap:
          name: web-config
YAML
wait_deploy $NS web
