#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# 1. <service>.<namespace>.svc.<cluster-domain>
FQDN=catalog.network-service-dns-backend.svc.cluster.local
echo "$FQDN" > "$COURSE/fqdn.txt"

# 2. A pod in another namespace reaches the Service via its FQDN
kubectl -n network-service-dns-client run checker --image=busybox:1.36 \
  --command -- sh -c "wget -qO- http://$FQDN; sleep 3600"

# 3. Headless Service: clusterIP None -> DNS returns the pod IPs (A records per pod)
kubectl -n network-service-dns-backend apply -f - <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: catalog-headless
spec:
  clusterIP: None
  selector:
    app: catalog
  ports:
  - port: 80
    targetPort: 80
    protocol: TCP
YAML

kubectl -n network-service-dns-client wait --for=condition=Ready pod/checker --timeout=90s
# Check: nslookup catalog-headless.network-service-dns-backend.svc.cluster.local lists the pod IPs
for i in $(seq 1 20); do
  kubectl -n network-service-dns-client logs checker 2>/dev/null | grep -q "Welcome to nginx" && break
  sleep 1
done
