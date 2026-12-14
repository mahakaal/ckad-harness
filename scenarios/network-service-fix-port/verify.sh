#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=network-service-fix-port

ORDERS_IPS="kubectl -n $NS get pods -l app=shop,tier=orders -o json | jq -r '.items[] | select(.metadata.deletionTimestamp == null) | .status.podIP' | sort -u"
EP_IPS="kubectl -n $NS get endpointslice -l kubernetes.io/service-name=orders -o json | jq -r '.items[].endpoints[]? | select(.conditions.ready) | .addresses[]' | sort -u"

expect 10 "Service orders still listens on 80/TCP (and was fixed)" "80 TCP" bash -c "kubectl -n $NS get svc orders -o json | jq -r 'select(.spec.selector.tier == \"orders\" or (.spec.ports[0].targetPort | tostring) != \"80\") | \"\\(.spec.ports[0].port) \\(.spec.ports[0].protocol)\"'"
check_sh 25 "Endpoints are exactly the orders pod IPs" "want=\$($ORDERS_IPS); got=\$($EP_IPS); echo \"want=[\$(echo \$want)] got=[\$(echo \$got)]\"; [ -n \"\$want\" ] && [ \"\$want\" = \"\$got\" ]"
expect 20 "Endpoints use container port 8080" 8080 bash -c "kubectl -n $NS get endpointslice -l kubernetes.io/service-name=orders -o json | jq -r '[.items[].ports[]?.port] | unique | map(tostring) | join(\",\")'"
check_sh 35 "Every request to http://orders returns orders-v1" "out=\$(in_pod $NS - sh -c 'for w in \$(seq 1 10); do wget -qO- -T 2 http://orders.$NS >/dev/null 2>/dev/null && break; sleep 2; done; for i in 1 2 3 4 5 6; do wget -qO- -T 3 http://orders.$NS || echo FAIL; done'); echo \"\$out\" | tr '\n' ' '; [ \"\$(echo \"\$out\" | grep -c '^orders-v1\$')\" -eq 6 ]"
expect 10 "Deployments untouched (orders 2, payments 1 ready, labels kept)" "shop orders 2 shop payments 1" bash -c "[ \"\$(kubectl -n $NS get svc orders -o jsonpath='{.spec.selector.tier}')\" = orders ] && kubectl -n $NS get deploy orders payments -o json | jq -r '[.items[] | \"\(.spec.template.metadata.labels.app) \(.spec.template.metadata.labels.tier) \(.status.readyReplicas)\"] | sort | join(\" \")'"

finish
