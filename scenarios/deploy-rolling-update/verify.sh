#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 15 "maxSurge is 1"            1 jp rollout-ns deploy/api .spec.strategy.rollingUpdate.maxSurge
expect 15 "maxUnavailable is 0"      0 jp rollout-ns deploy/api .spec.strategy.rollingUpdate.maxUnavailable
expect 10 "minReadySeconds is 3"     3 jp rollout-ns deploy/api .spec.minReadySeconds
expect 20 "Image is nginx:1.26"      nginx:1.26 jp rollout-ns deploy/api '.spec.template.spec.containers[0].image'
expect 15 "change-cause annotation"  "upgrade to 1.26" jp rollout-ns deploy/api '.metadata.annotations.kubernetes\.io/change-cause'
expect 25 "Rollout to nginx:1.26 complete (4/4/4)" "nginx:1.26 4/4/4" jp rollout-ns deploy/api '.spec.template.spec.containers[0].image} {.status.updatedReplicas}/{.status.availableReplicas}/{.spec.replicas'

finish
