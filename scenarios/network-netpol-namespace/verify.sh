#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=network-netpol-namespace
MON=network-netpol-namespace-monitoring
DEV=network-netpol-namespace-dev
NP="kubectl -n $NS get netpol api-allow-monitoring -o json"
URL=http://api.$NS

expect 10 "Namespace $MON labelled team=monitoring" monitoring jp - ns/$MON '.metadata.labels.team'
expect 10 "api-allow-monitoring selects app=api, policyTypes Ingress only" "api Ingress" bash -c "$NP | jq -r '\"\(.spec.podSelector.matchLabels.app) \(.spec.policyTypes | join(\",\"))\"'"
expect 15 "One peer combines namespaceSelector team=monitoring AND podSelector role=scraper" "true" bash -c "$NP | jq '[.spec.ingress[]?.from[]? | select(.namespaceSelector.matchLabels.team == \"monitoring\" and .podSelector.matchLabels.role == \"scraper\")] | length > 0'"
expect 10 "ipBlock 172.31.0.0/16 allowed, only on TCP 80" "true" bash -c "$NP | jq '. as \$np | [.spec.ingress[]? | select(any(.from[]?; .ipBlock.cidr == \"172.31.0.0/16\")) | select((.ports | length) == 1 and .ports[0].port == 80 and (.ports[0].protocol // \"TCP\") == \"TCP\")] | (length > 0) and ([\$np.spec.ingress[] | (.ports // []) | length == 0] | any | not)'"
expect_match 15 "role=scraper pod in $MON reaches api" "Welcome to nginx" bash -c "kubectl -n $NS get netpol api-allow-monitoring >/dev/null && probe $MON $URL role=scraper"
check 15 "Unlabelled pod in $MON is blocked" probe_blocked $MON api.$NS 80
check 15 "role=scraper pod in $DEV is blocked" probe_blocked $DEV api.$NS 80 role=scraper
check 10 "Pod in $NS itself is blocked" probe_blocked $NS api 80 role=scraper

finish
