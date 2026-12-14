#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=deploy-blue-green-preview

# same_ips <service> <pod-selector>: ready endpoint IPs == IPs of live, ready pods
same_ips='
  ns=deploy-blue-green-preview svc=$1 sel=$2
  eps=$(kubectl -n $ns get endpointslices -l kubernetes.io/service-name=$svc -o json \
    | jq -r "[.items[].endpoints[]? | select(.conditions.ready) | .addresses[0]] | sort | .[]")
  pods=$(kubectl -n $ns get pods -l "$sel" -o json \
    | jq -r "[.items[] | select(.metadata.deletionTimestamp == null and .status.podIP != null) | .status.podIP] | sort | .[]")
  [ "$(printf "%s\n" $eps | grep -c .)" = 3 ] && [ "$eps" = "$pods" ] || { echo "$svc endpoints: $(echo $eps)"; exit 1; }'

expect 15 "web-green runs nginx:1.27 with labels app=web,version=green" "nginx:1.27 web green" jp $NS deploy/web-green \
  '.spec.template.spec.containers[0].image} {.spec.template.metadata.labels.app} {.spec.template.metadata.labels.version'
expect 15 "web-green: 3/3 ready" "3 3" jp $NS deploy/web-green '.spec.replicas} {.status.readyReplicas'
expect 10 "Service web-preview selects app=web,version=green on port 80" "green 80" jp $NS svc/web-preview \
  '.spec.selector.version} {.spec.ports[0].port'
check_sh 20 "web-preview endpoints are exactly the 3 green pods" "bash -c '$same_ips' _ web-preview version=green,app=web"
expect 10 "Service web selects version=green" green jp $NS svc/web .spec.selector.version
check_sh 20 "web endpoints are exactly the 3 green pods" "bash -c '$same_ips' _ web version=green,app=web"
check_sh 10 "web-blue still runs 3 ready replicas" \
  "[ \"\$(jp $NS svc/web .spec.selector.version)\" = green ] && [ \"\$(jp $NS deploy/web-blue '.spec.replicas} {.status.readyReplicas')\" = '3 3' ]"

finish
