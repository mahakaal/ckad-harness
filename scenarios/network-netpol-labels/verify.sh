#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 35 "client has role=api-client and env=prod" "api-client prod" jp np-labels-ns pod/client '.metadata.labels.role} {.metadata.labels.env'
expect_match 40 "client reaches http://backend" "Welcome to nginx" kubectl -n np-labels-ns exec client -- wget -qO- -T 3 http://backend
# The constraints only earn points once the task has been attempted.
LABELLED='[ "$(kubectl -n np-labels-ns get pod client -o jsonpath={.metadata.labels.role})" = api-client ]'
check_sh 15 "NetworkPolicies and backend untouched" "$LABELLED && [ \"\$(kubectl -n np-labels-ns get netpol --no-headers | wc -l | tr -d ' ')\" = 2 ] && [ \"\$(kubectl -n np-labels-ns get netpol backend-ingress -o jsonpath='{.metadata.generation}')\" = 1 ] && [ \"\$(kubectl -n np-labels-ns get pod backend -o jsonpath='{.metadata.labels.app}')\" = backend ]"
check_sh 10 "Unlabelled pods are still blocked" "$LABELLED && probe_blocked np-labels-ns backend 80"

finish
