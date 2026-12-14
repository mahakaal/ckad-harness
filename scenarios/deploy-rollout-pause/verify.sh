#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=deploy-rollout-pause
C='.spec.template.spec.containers[?(@.name=="api")]'

expect 15 "Container api runs nginx:1.27" nginx:1.27 jp $NS deploy/api "$C.image"
expect 15 "Requests cpu=50m memory=64Mi" "50m 64Mi" jp $NS deploy/api "$C.resources.requests.cpu} {$C.resources.requests.memory"
expect 10 "Limits cpu=100m memory=128Mi" "100m 128Mi" jp $NS deploy/api "$C.resources.limits.cpu} {$C.resources.limits.memory"
expect 15 "Env APP_MODE=production" production jp $NS deploy/api "$C.env[?(@.name==\"APP_MODE\")].value"
check_sh 10 "Rollout resumed (not paused) after the update" \
  "[ \"\$(jp $NS deploy/api '$C.image')\" = nginx:1.27 ] && [ \"\$(jp $NS deploy/api .spec.paused)\" != true ]"
expect 20 "All changes shipped as a single revision (revision 2, 2 ReplicaSets)" "2 2" bash -c \
  "echo \$(jp $NS deploy/api '.metadata.annotations.deployment\.kubernetes\.io/revision') \$(kubectl -n $NS get rs -l app=api -o name | wc -l)"
expect 15 "Rollout complete: 3/3 updated and available on nginx:1.27" "nginx:1.27 3 3 3" jp $NS deploy/api \
  "$C.image} {.status.updatedReplicas} {.status.availableReplicas} {.status.replicas"

finish
