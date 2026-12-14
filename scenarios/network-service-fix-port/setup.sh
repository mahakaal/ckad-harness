#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n network-service-fix-port apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
spec:
  replicas: 2
  selector:
    matchLabels: {app: shop, tier: orders}
  template:
    metadata:
      labels: {app: shop, tier: orders}
    spec:
      containers:
      - name: orders
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo orders-v1 > /www/index.html && exec httpd -f -p 8080 -h /www"]
        ports:
        - name: http
          containerPort: 8080
---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: payments
spec:
  replicas: 1
  selector:
    matchLabels: {app: shop, tier: payments}
  template:
    metadata:
      labels: {app: shop, tier: payments}
    spec:
      containers:
      - name: payments
        image: busybox:1.36
        command: ["sh", "-c", "mkdir -p /www && echo payments-v1 > /www/index.html && exec httpd -f -p 8080 -h /www"]
        ports:
        - name: http
          containerPort: 8080
---
apiVersion: v1
kind: Service
metadata:
  name: orders
spec:
  selector:
    app: shop
  ports:
  - name: web
    port: 80
    protocol: TCP
    targetPort: 80
YAML
wait_deploy network-service-fix-port orders
wait_deploy network-service-fix-port payments
