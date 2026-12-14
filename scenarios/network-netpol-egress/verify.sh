#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=network-netpol-egress
NP="kubectl -n $NS get netpol client-egress -o json"

expect 10 "client-egress selects app=client, policyTypes Egress only" "client Egress" bash -c "$NP | jq -r '\"\(.spec.podSelector.matchLabels.app) \(.spec.policyTypes | join(\",\"))\"'"
expect 15 "Egress to app=db on TCP 6379" "true" bash -c "$NP | jq '[.spec.egress[]? | select(any(.to[]?; .podSelector.matchLabels.app == \"db\" and .namespaceSelector == null) and any(.ports[]?; .port == 6379 and (.protocol // \"TCP\") == \"TCP\"))] | length > 0'"
expect 15 "Egress to kube-system/kube-dns on UDP+TCP 53" "true" bash -c "$NP | jq '[.spec.egress[]? | select(any(.to[]?; .namespaceSelector.matchLabels[\"kubernetes.io/metadata.name\"] == \"kube-system\" and .podSelector.matchLabels[\"k8s-app\"] == \"kube-dns\") and any(.ports[]?; .port == 53 and .protocol == \"UDP\") and any(.ports[]?; .port == 53 and (.protocol // \"TCP\") == \"TCP\"))] | length > 0'"
expect 10 "No other egress destinations (no ipBlock, no empty selectors)" "0" bash -c "$NP | jq -e '.spec.egress | length > 0' >/dev/null && $NP | jq '[.spec.egress[] | (.to // [{}])[] | select(.ipBlock != null or (.podSelector == null and .namespaceSelector == null) or ((.podSelector // {}) == {} and .namespaceSelector == null))] | length'"
check_sh 20 "client reaches db:6379 by DNS name (with the policy in place)" "kubectl -n $NS get netpol client-egress >/dev/null && kubectl -n $NS exec client -- nc -z -w 3 db 6379"
# Exec into client itself: kindnet may not yet know a freshly started probe pod
# as selected by the policy. "rc=" is only printed when the exec really ran.
expect_match 15 "client cannot reach web:80" '^rc=[1-9]' bash -c "kubectl -n $NS get netpol client-egress >/dev/null && kubectl -n $NS exec client -- sh -c 'nc -z -w 3 web 80; echo rc=\$?'"
expect_match 15 "client cannot reach a web pod IP directly" '^rc=[1-9]' bash -c "ip=\$(kubectl -n $NS get pods -l app=web -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null) | .status.podIP][0] // empty'); [ -n \"\$ip\" ] && kubectl -n $NS get netpol client-egress >/dev/null && kubectl -n $NS exec client -- sh -c \"nc -z -w 3 \$ip 80; echo rc=\\\$?\""

finish
