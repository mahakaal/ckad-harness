#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=observe-oom
R='.spec.template.spec.containers[?(@.name=="worker")].resources'
expect 20 "reason.txt is OOMKilled" OOMKilled bash -c "tr -d ' \n' < '$COURSE/reason.txt'"
expect 30 "Memory limit is 320Mi" 320Mi jp $NS deploy/cruncher "$R.limits.memory"
expect 10 "Memory request still 64Mi (with the new limit)" "64Mi 320Mi" jp $NS deploy/cruncher "$R.requests.memory} {$R.limits.memory"
expect 10 "Command unchanged (with the new limit)" "320Mi sh -c (head -c 200m /dev/zero; sleep 86400) | tail" bash -c "kubectl -n $NS get deploy cruncher -o json | jq -r '.spec.template.spec.containers[] | select(.name==\"worker\") | \"\(.resources.limits.memory) \(.command | join(\" \"))\"'"
expect 30 "Current pod (320Mi limit) ready with 0 restarts" "1 1 0" bash -c "sleep 5; kubectl -n $NS get pods -l app=cruncher -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null) | select(.spec.containers[0].resources.limits.memory == \"320Mi\")] | \"\(length) \([.[] | select(any(.status.conditions[]?; .type==\"Ready\" and .status==\"True\"))] | length) \([.[].status.containerStatuses[]?.restartCount] | add // 0)\"'"

finish
