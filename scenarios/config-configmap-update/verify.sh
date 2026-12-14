#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=config-configmap-update
export NS

expect 20 "web-config: color=green, mode still dev" "green dev" jp $NS cm/web-config '.data.color} {.data.mode'
expect 15 "web-config updated and Deployment web has 2/2 updated, available replicas" "green 2 2 2" bash -c "echo \$(kubectl -n $NS get cm web-config -o jsonpath='{.data.color}') \$(kubectl -n $NS get deploy web -o jsonpath='{.spec.replicas} {.status.updatedReplicas} {.status.availableReplicas}')"
check_sh 25 "COLOR=green in every running web pod" '
  pods=$(kubectl -n $NS get pods -l app=web -o json | jq -r "[.items[] | select(.metadata.deletionTimestamp == null and .status.phase == \"Running\")] | .[].metadata.name")
  [ "$(echo "$pods" | grep -c .)" -eq 2 ] || { echo "expected 2 running pods"; exit 1; }
  for p in $pods; do v=$(kubectl -n $NS exec "$p" -- printenv COLOR); [ "$v" = green ] || { echo "$p: COLOR=$v"; exit 1; }; done'
check_sh 10 "/etc/web/color is green in every running web pod" '
  pods=$(kubectl -n $NS get pods -l app=web -o json | jq -r "[.items[] | select(.metadata.deletionTimestamp == null and .status.phase == \"Running\")] | .[].metadata.name")
  [ -n "$pods" ] || exit 1
  for p in $pods; do v=$(kubectl -n $NS exec "$p" -- cat /etc/web/color); [ "$v" = green ] || { echo "$p: $v"; exit 1; }; done'
expect 15 "ConfigMap web-release has version=2.4.0 only" '{"version":"2.4.0"}' bash -c "kubectl -n $NS get cm web-release -o json | jq -c .data"
expect 15 "ConfigMap web-release is immutable" true jp $NS cm/web-release .immutable

finish
