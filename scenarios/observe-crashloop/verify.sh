#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=observe-crashloop
CMD="kubectl -n $NS get deploy status-page -o json | jq -r '.spec.template.spec.containers[0].command | join(\" \")'"
check_sh 20 "Command uses '-h /var/www' instead of the invalid -H" "c=\$($CMD); echo \"\$c\" | grep -q -- '-h /var/www' && ! echo \"\$c\" | grep -q -- ' -H '"
expect   10 "Image still busybox:1.36 (with the fix)" "busybox:1.36" bash -c "$CMD | grep -q -- '-h /var/www' && kubectl -n $NS get deploy status-page -o jsonpath='{.spec.template.spec.containers[0].image}'"
expect   25 "2/2 current pods ready, 0 restarts" "2 2 0" bash -c "kubectl -n $NS get pods -l app=status-page -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null)] | \"\(length) \([.[] | select(any(.status.conditions[]?; .type==\"Ready\" and .status==\"True\"))] | length) \([.[].status.containerStatuses[]?.restartCount] | add // 0)\"'"
expect   15 "Deployment 2/2 available" "2/2" jp $NS deploy/status-page '.status.availableReplicas}/{.spec.replicas'
expect_match 30 "http://status-page serves the status page" "all systems operational" probe $NS http://status-page

finish
