#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=observe-probes-exec
C='.spec.template.spec.containers[?(@.name=="app")]'
expect 25 "readinessProbe runs 'cat /tmp/ready'" '["cat","/tmp/ready"]' bash -c "kubectl -n $NS get deploy checkout -o json | jq -c '.spec.template.spec.containers[] | select(.name==\"app\") | .readinessProbe.exec.command'"
expect 10 "readinessProbe delay 5, period 3" "5 3" jp $NS deploy/checkout "$C.readinessProbe.initialDelaySeconds} {$C.readinessProbe.periodSeconds"
expect 20 "livenessProbe HTTP GET / :80" "/ 80" jp $NS deploy/checkout "$C.livenessProbe.httpGet.path} {$C.livenessProbe.httpGet.port"
expect 15 "livenessProbe delay 15, period 10, failures 4" "15 10 4" jp $NS deploy/checkout "$C.livenessProbe.initialDelaySeconds} {$C.livenessProbe.periodSeconds} {$C.livenessProbe.failureThreshold"
expect 10 "Probes added, container command unchanged" "sh -c (sleep 10; touch /tmp/ready) & exec nginx -g 'daemon off;'" bash -c "kubectl -n $NS get deploy checkout -o json | jq -r '.spec.template.spec.containers[] | select(.name==\"app\" and .readinessProbe != null) | .command | join(\" \")'"
expect 20 "2/2 probed pods ready, no restarts" "2 2 0" bash -c "kubectl -n $NS get pods -l app=checkout -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null) | select(.spec.containers[0].readinessProbe.exec != null)] | \"\(length) \([.[] | select(any(.status.conditions[]?; .type==\"Ready\" and .status==\"True\"))] | length) \([.[].status.containerStatuses[]?.restartCount] | add // 0)\"'"

finish
