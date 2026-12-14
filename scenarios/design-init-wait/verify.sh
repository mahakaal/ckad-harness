#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=design-init-wait
expect 15 "Service cache-svc is ClusterIP 6379 -> 6379" "ClusterIP 6379 6379" jp $NS svc/cache-svc '.spec.type} {.spec.ports[0].port} {.spec.ports[0].targetPort'
expect 20 "Selector is exactly app=cache,tier=backend" '{"app":"cache","tier":"backend"}' bash -c "kubectl -n $NS get svc cache-svc -o json | jq -cS '.spec.selector'"
check_sh 15 "Service endpoints are only pod cache" "
  want=\$(kubectl -n $NS get pod cache -o jsonpath='{.status.podIP}')
  got=\$(kubectl -n $NS get endpointslices -l kubernetes.io/service-name=cache-svc -o json | jq -r '[.items[].endpoints[]?.addresses[]] | sort | join(\",\")')
  echo \"endpoints: \$got\"; [ -n \"\$want\" ] && [ \"\$got\" = \"\$want\" ]"
expect 15 "Both init containers completed" "Completed Completed" jp $NS pod/api '.status.initContainerStatuses[*].state.terminated.reason'
expect 25 "Pod api is Running and ready" "Running true" jp $NS pod/api '.status.phase} {.status.containerStatuses[0].ready'
check_sh 10 "Pod api was not modified (both init containers still present)" "
  kubectl -n $NS get pod api -o json | jq -e '.status.phase == \"Running\" and ([.spec.initContainers[].name] == [\"wait-dns\", \"wait-port\"])' >/dev/null"

finish
