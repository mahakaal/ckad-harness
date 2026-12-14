#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 20 "Liveness probe still present (httpGet)" "1" bash -c "kubectl -n crash-ns get deploy billing -o json | jq '[.spec.template.spec.containers[0].livenessProbe | select(. != null)] | length'"
expect 30 "Liveness probe targets / on port 80" "/ 80" jp crash-ns deploy/billing '.spec.template.spec.containers[0].livenessProbe.httpGet.path} {.spec.template.spec.containers[0].livenessProbe.httpGet.port'
expect 25 "Both replicas available with the fixed probe" "80 2/2" jp crash-ns deploy/billing '.spec.template.spec.containers[0].livenessProbe.httpGet.port} {.status.availableReplicas}/{.spec.replicas'
check_sh 25 "Pods with the fixed probe have not restarted" "[ \"\$(kubectl -n crash-ns get deploy billing -o jsonpath='{.spec.template.spec.containers[0].livenessProbe.httpGet.port}')\" = 80 ] && [ \"\$(kubectl -n crash-ns get pods -l app=billing -o json | jq '[.items[] | select(.metadata.deletionTimestamp == null) | .status.containerStatuses[0].restartCount] | add')\" = 0 ]"

finish
