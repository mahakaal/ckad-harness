#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
B=network-service-dns-backend
C=network-service-dns-client
FQDN=catalog.$B.svc.cluster.local

expect 15 "fqdn.txt contains the Service FQDN" "$FQDN" bash -c "sed -e 's/\.$//' '$COURSE/fqdn.txt' | head -n1 | tr -d '[:space:]'"
expect 10 "Pod checker runs busybox:1.36" "busybox:1.36 Running" jp $C pod/checker '.spec.containers[0].image} {.status.phase'
check_sh 10 "checker uses the FQDN of catalog" "kubectl -n $C get pod checker -o json | jq -r '.spec.containers[0] | (.command // []) + (.args // []) | join(\" \")' | grep -q '$FQDN'"
expect_match 15 "checker logs contain the nginx page" "Welcome to nginx" kubectl -n $C logs checker
expect 15 "catalog-headless is headless and selects app=catalog" "None catalog" jp $B svc/catalog-headless '.spec.clusterIP} {.spec.selector.app'
expect 10 "catalog-headless port 80 -> 80/TCP" "80 80 TCP" jp $B svc/catalog-headless '.spec.ports[0].port} {.spec.ports[0].targetPort} {.spec.ports[0].protocol'
check_sh 25 "Headless DNS name resolves to exactly the catalog pod IPs" "
  want=\$(kubectl -n $B get pods -l app=catalog -o json | jq -r '.items[] | select(.metadata.deletionTimestamp == null and .status.podIP != null) | .status.podIP' | sort -u)
  got=\$(in_pod $C - nslookup catalog-headless.$B.svc.cluster.local | awk '/^Address/ {print \$NF}' | grep -v ':53\$' | grep -E '^[0-9.]+\$' | sort -u)
  echo \"want=[\$(echo \$want)] got=[\$(echo \$got)]\"
  [ -n \"\$want\" ] && [ \"\$want\" = \"\$got\" ]"

finish
