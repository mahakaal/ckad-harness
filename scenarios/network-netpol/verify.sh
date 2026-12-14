#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 15 "default-deny selects all pods, Ingress, no rules" '{} Ingress 0' bash -c "kubectl -n netpol-ns get netpol default-deny -o json | jq -r '\"\(.spec.podSelector | tostring) \(.spec.policyTypes | join(\",\")) \(.spec.ingress // [] | length)\"'"
expect 15 "api-allow-frontend: app=api <- app=frontend :80" "api frontend 80" jp netpol-ns netpol/api-allow-frontend '.spec.podSelector.matchLabels.app} {.spec.ingress[0].from[0].podSelector.matchLabels.app} {.spec.ingress[0].ports[0].port'
expect 15 "db-allow-api: app=db <- app=api :6379" "db api 6379" jp netpol-ns netpol/db-allow-api '.spec.podSelector.matchLabels.app} {.spec.ingress[0].from[0].podSelector.matchLabels.app} {.spec.ingress[0].ports[0].port'
expect_match 15 "frontend can reach api:80 (with policies in place)" "Welcome to nginx" bash -c "kubectl -n netpol-ns get netpol default-deny api-allow-frontend >/dev/null && probe netpol-ns http://api app=frontend"
check    15 "other pods cannot reach api" probe_blocked netpol-ns api 80 app=intruder
check_sh 10 "api can reach db:6379 (with policies in place)" "kubectl -n netpol-ns get netpol default-deny db-allow-api >/dev/null && probe_tcp netpol-ns db 6379 app=api"
check    15 "frontend cannot reach db" probe_blocked netpol-ns db 6379 app=frontend

finish
