#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=deploy-canary-promote
C='.spec.template.spec.containers[?(@.name=="app")]'

check_sh 10 "phase1.txt says stable=7 and canary=3" \
  "[ \"\$(grep -v '^[[:space:]]*\$' '$COURSE/phase1.txt' | tr -d ' \r' | sort | paste -sd,)\" = 'canary=3,stable=7' ]"
expect 15 "checkout-stable runs nginx:1.27" nginx:1.27 jp $NS deploy/checkout-stable "$C.image"
expect 15 "checkout-stable has CHECKOUT_FLOW=express and PAYMENT_RETRIES=3" "express 3" jp $NS deploy/checkout-stable \
  "$C.env[?(@.name==\"CHECKOUT_FLOW\")].value} {$C.env[?(@.name==\"PAYMENT_RETRIES\")].value"
expect 15 "checkout-stable: 10/10 ready on nginx:1.27" "nginx:1.27 10 10 10" jp $NS deploy/checkout-stable \
  "$C.image} {.spec.replicas} {.status.updatedReplicas} {.status.readyReplicas"
expect 15 "checkout-canary kept but scaled to 0" "0 0" bash -c \
  "echo \$(jp $NS deploy/checkout-canary .spec.replicas) \$(kubectl -n $NS get pods -l track=canary -o json | jq '[.items[] | select(.metadata.deletionTimestamp == null)] | length')"
check_sh 5 "Service checkout selector unchanged (app=checkout)" \
  "[ \"\$(jp $NS deploy/checkout-canary .spec.replicas)\" = 0 ] && [ \"\$(jp $NS svc/checkout .spec.selector)\" = '{\"app\":\"checkout\"}' ]"
check_sh 25 "Service checkout: 10 ready endpoints, all stable pods on nginx:1.27" '
  ns=deploy-canary-promote
  eps=$(kubectl -n $ns get endpointslices -l kubernetes.io/service-name=checkout -o json \
    | jq -r "[.items[].endpoints[]? | select(.conditions.ready) | .addresses[0]] | sort | .[]")
  pods=$(kubectl -n $ns get pods -l app=checkout,track=stable -o json \
    | jq -r "[.items[] | select(.metadata.deletionTimestamp == null and .status.podIP != null)
              | select(.spec.containers[0].image == \"nginx:1.27\") | .status.podIP] | sort | .[]")
  [ "$(printf "%s\n" $eps | grep -c .)" = 10 ] && [ "$eps" = "$pods" ] || { echo "endpoints: $(echo $eps | wc -w)"; exit 1; }'

finish
