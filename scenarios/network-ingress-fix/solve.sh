#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=network-ingress-fix

# Find what really exists:
kubectl get ingressclass
kubectl -n $NS get svc -o custom-columns=NAME:.metadata.name,PORT-NAMES:.spec.ports[*].name,PORTS:.spec.ports[*].port
# Problems: class nginx-internal does not exist, Service blog-svc does not exist,
# blog-admin has no port "administration" (it is "admin"), pathTypes are not Prefix.
kubectl -n $NS apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: blog
spec:
  ingressClassName: network-ingress-fix-class
  rules:
  - host: blog.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: blog
            port:
              name: http
      - path: /admin
        pathType: Prefix
        backend:
          service:
            name: blog-admin
            port:
              name: admin
YAML
kubectl -n $NS describe ingress blog
