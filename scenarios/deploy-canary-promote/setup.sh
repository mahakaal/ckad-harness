#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-stable
  namespace: deploy-canary-promote
spec:
  replicas: 4
  selector:
    matchLabels: {app: checkout, track: stable}
  template:
    metadata:
      labels: {app: checkout, track: stable}
    spec:
      containers:
      - name: app
        image: nginx:1.26
        env:
        - {name: CHECKOUT_FLOW, value: classic}
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: checkout-canary
  namespace: deploy-canary-promote
spec:
  replicas: 1
  selector:
    matchLabels: {app: checkout, track: canary}
  template:
    metadata:
      labels: {app: checkout, track: canary}
    spec:
      containers:
      - name: app
        image: nginx:1.27
        env:
        - {name: CHECKOUT_FLOW, value: express}
        - {name: PAYMENT_RETRIES, value: "3"}
---
apiVersion: v1
kind: Service
metadata:
  name: checkout
  namespace: deploy-canary-promote
spec:
  selector: {app: checkout}
  ports:
  - port: 80
    targetPort: 80
YAML
wait_deploy deploy-canary-promote checkout-stable
wait_deploy deploy-canary-promote checkout-canary
