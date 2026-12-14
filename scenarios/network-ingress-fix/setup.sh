#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=network-ingress-fix

# Cluster-scoped IngressClass (named after the task, removed in cleanup.sh)
kubectl delete ingressclass network-ingress-fix-class --ignore-not-found >/dev/null
kubectl apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: IngressClass
metadata:
  name: network-ingress-fix-class
spec:
  controller: example.com/ckad-ingress-controller
YAML

kubectl -n $NS create deployment blog --image=nginx:1.27 --port=80
kubectl -n $NS apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: blog
spec:
  selector: {app: blog}
  ports:
  - name: http
    port: 80
    targetPort: 80
---
apiVersion: v1
kind: Service
metadata:
  name: blog-admin
spec:
  selector: {app: blog}
  ports:
  - name: admin
    port: 9090
    targetPort: 80
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: blog
spec:
  ingressClassName: nginx-internal
  rules:
  - host: blog.ckad.local
    http:
      paths:
      - path: /
        pathType: ImplementationSpecific
        backend:
          service:
            name: blog-svc
            port:
              name: http
      - path: /admin
        pathType: Exact
        backend:
          service:
            name: blog-admin
            port:
              name: administration
YAML
