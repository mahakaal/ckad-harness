#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n design-init-wait apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: cache
  labels: {app: cache, tier: backend}
spec:
  containers:
  - name: redis
    image: redis:7-alpine
    ports:
    - containerPort: 6379
---
apiVersion: v1
kind: Pod
metadata:
  name: cache-legacy
  labels: {app: cache, tier: legacy}
spec:
  containers:
  - name: legacy
    image: busybox:1.36
    command: ["sh", "-c", "sleep 36000"]
---
apiVersion: v1
kind: Pod
metadata:
  name: api
  labels: {app: api}
spec:
  initContainers:
  - name: wait-dns
    image: busybox:1.36
    command: ["sh", "-c", "until nslookup cache-svc.design-init-wait.svc.cluster.local; do echo waiting for service cache-svc; sleep 2; done"]
  - name: wait-port
    image: busybox:1.36
    command: ["sh", "-c", "until nc -z -w 2 cache-svc 6379; do echo waiting for cache-svc:6379; sleep 2; done"]
  containers:
  - name: api
    image: nginx:1.27
    ports:
    - containerPort: 80
YAML
kubectl -n design-init-wait wait --for=condition=Ready pod/cache pod/cache-legacy --timeout=120s
