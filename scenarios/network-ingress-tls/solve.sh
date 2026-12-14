#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Imperative alternative (path "/*" => Prefix, "/healthz" => Exact):
#   kubectl -n network-ingress-tls create ingress portal --class=nginx \
#     --rule='portal.ckad.local/*=portal-web:80,tls=portal-tls' \
#     --rule='portal.ckad.local/healthz=portal-health:8080' \
#     --default-backend=portal-default:80
kubectl -n network-ingress-tls apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: portal
spec:
  ingressClassName: nginx
  defaultBackend:
    service:
      name: portal-default
      port:
        number: 80
  tls:
  - hosts:
    - portal.ckad.local
    secretName: portal-tls
  rules:
  - host: portal.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: portal-web
            port:
              number: 80
      - path: /healthz
        pathType: Exact
        backend:
          service:
            name: portal-health
            port:
              number: 8080
YAML
