#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 20 "catalog uses nginx:1.27" nginx:1.27 jp debug-ns deploy/catalog '.spec.template.spec.containers[0].image'
expect 20 "catalog has 2 available replicas" 2 jp debug-ns deploy/catalog .status.availableReplicas
expect 10 "search keeps cpu request 50m" 50m jp debug-ns deploy/search '.spec.template.spec.containers[0].resources.requests.cpu'
check_sh 20 "search memory request/limit <= 128Mi" "kubectl -n debug-ns get deploy search -o json | jq -e '.spec.template.spec.containers[0].resources | [.requests.memory, .limits.memory] | map(select(. != null)) | length > 0 and all(test(\"^([0-9]+)(Mi|Ki)$\") and ((capture(\"^(?<n>[0-9]+)(?<u>Mi|Ki)$\") | if .u == \"Mi\" then (.n|tonumber) else (.n|tonumber)/1024 end) <= 128))'"
expect 30 "search has 1 available replica" 1 jp debug-ns deploy/search .status.availableReplicas

finish
