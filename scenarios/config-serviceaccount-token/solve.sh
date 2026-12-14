#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-serviceaccount-token
# 1. ServiceAccount with automount disabled
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: ServiceAccount
metadata:
  name: metrics-agent
automountServiceAccountToken: false
YAML

# 2. Pod with a projected, audience-bound token
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: agent
spec:
  serviceAccountName: metrics-agent
  containers:
  - name: agent
    image: busybox:1.36
    command: ["sleep", "3600"]
    volumeMounts:
    - name: vault-token
      mountPath: /var/run/secrets/vault
      readOnly: true
  volumes:
  - name: vault-token
    projected:
      sources:
      - serviceAccountToken:
          audience: vault.ckad.io
          expirationSeconds: 3600
          path: token
YAML
kubectl -n $NS wait --for=condition=Ready pod/agent --timeout=120s
