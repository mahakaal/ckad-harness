#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-canary-promote

# Phase 1: 10 pods, 30% canary -> 3 canary + 7 stable
kubectl -n $NS scale deployment checkout-stable --replicas=7
kubectl -n $NS scale deployment checkout-canary --replicas=3
printf 'stable=7\ncanary=3\n' > "$COURSE/phase1.txt"
wait_deploy $NS checkout-stable
wait_deploy $NS checkout-canary

# Phase 2: copy the canary's image and env to stable
kubectl -n $NS get deployment checkout-canary -o jsonpath='{.spec.template.spec.containers[0]}{"\n"}'
kubectl -n $NS set image deployment/checkout-stable app=nginx:1.27
kubectl -n $NS set env deployment/checkout-stable -c app CHECKOUT_FLOW=express PAYMENT_RETRIES=3
kubectl -n $NS scale deployment checkout-stable --replicas=10
wait_deploy $NS checkout-stable 180s
# only now drain the canary
kubectl -n $NS scale deployment checkout-canary --replicas=0
wait_deploy $NS checkout-canary
kubectl -n $NS wait --for=delete pod -l app=checkout,track=canary --timeout=90s
kubectl -n $NS get endpointslices -l kubernetes.io/service-name=checkout
