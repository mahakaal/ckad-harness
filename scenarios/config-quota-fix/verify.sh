#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

R='.spec.template.spec.containers[0].resources'
expect 15 "Quota unchanged" "500m 256Mi 1 512Mi" jp budget-ns quota/budget '.spec.hard.requests\.cpu} {.spec.hard.requests\.memory} {.spec.hard.limits\.cpu} {.spec.hard.limits\.memory'
expect 20 "Requests cpu 100m / memory 64Mi" "100m 64Mi" jp budget-ns deploy/reporter "$R.requests.cpu} {$R.requests.memory"
expect 20 "Limits cpu 200m / memory 128Mi" "200m 128Mi" jp budget-ns deploy/reporter "$R.limits.cpu} {$R.limits.memory"
expect 45 "3 replicas available" "3/3" jp budget-ns deploy/reporter '.status.availableReplicas}/{.spec.replicas'

finish
