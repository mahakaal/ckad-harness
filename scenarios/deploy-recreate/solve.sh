#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-recreate

# 1. Recreate strategy: the rollingUpdate block must be removed at the same time
#    (the API rejects rollingUpdate together with type Recreate)
kubectl -n $NS patch deployment ledger \
  -p '{"spec":{"strategy":{"type":"Recreate","rollingUpdate":null}}}'

# 2. New image: the old pod is terminated before the new one starts
kubectl -n $NS set image deployment/ledger ledger=nginx:1.26
wait_deploy $NS ledger 180s
kubectl -n $NS get deploy ledger -o jsonpath='{.spec.strategy}{"\n"}'
