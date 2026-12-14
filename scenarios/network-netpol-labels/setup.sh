#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n np-labels-ns run backend --image=nginx:1.27 --labels=app=backend --port=80
kubectl -n np-labels-ns expose pod backend --port=80
kubectl -n np-labels-ns run client --image=busybox:1.36 --labels=app=client --command -- sleep 36000
kubectl -n np-labels-ns apply -f - <<'EOF'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: deny-all-ingress
spec:
  podSelector: {}
  policyTypes: ["Ingress"]
---
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: backend-ingress
spec:
  podSelector:
    matchLabels: {app: backend}
  policyTypes: ["Ingress"]
  ingress:
  - from:
    - podSelector:
        matchLabels: {role: api-client, env: prod}
    ports:
    - port: 80
EOF
kubectl -n np-labels-ns wait --for=condition=Ready pod --all --timeout=120s
