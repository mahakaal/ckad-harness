#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl label namespace network-netpol-namespace-monitoring team=monitoring --overwrite

# from: two peers (OR):
#  1. namespaceSelector AND podSelector in ONE element (no "-" before podSelector)
#  2. an ipBlock
kubectl -n network-netpol-namespace apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: api-allow-monitoring
spec:
  podSelector:
    matchLabels:
      app: api
  policyTypes:
  - Ingress
  ingress:
  - from:
    - namespaceSelector:
        matchLabels:
          team: monitoring
      podSelector:
        matchLabels:
          role: scraper
    - ipBlock:
        cidr: 172.31.0.0/16
    ports:
    - protocol: TCP
      port: 80
YAML
