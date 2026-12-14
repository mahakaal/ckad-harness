#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Two egress rules (OR-ed): the db pods on 6379, and CoreDNS on 53.
# For DNS, namespaceSelector and podSelector are in ONE element (= AND).
kubectl -n network-netpol-egress apply -f - <<'YAML'
apiVersion: networking.k8s.io/v1
kind: NetworkPolicy
metadata:
  name: client-egress
spec:
  podSelector:
    matchLabels:
      app: client
  policyTypes:
  - Egress
  egress:
  - to:
    - podSelector:
        matchLabels:
          app: db
    ports:
    - protocol: TCP
      port: 6379
  - to:
    - namespaceSelector:
        matchLabels:
          kubernetes.io/metadata.name: kube-system
      podSelector:
        matchLabels:
          k8s-app: kube-dns
    ports:
    - protocol: UDP
      port: 53
    - protocol: TCP
      port: 53
YAML

# Check from the client pod itself
sleep 3
kubectl -n network-netpol-egress exec client -- nc -z -w 3 db 6379 && echo "db reachable"
kubectl -n network-netpol-egress exec client -- nc -z -w 3 web 80 || echo "web blocked"
