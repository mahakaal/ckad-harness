#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 20 "Quota team-quota hard limits" "5 1 1Gi 2 2Gi" jp quota-ns quota/team-quota '.spec.hard.pods} {.spec.hard.requests\.cpu} {.spec.hard.requests\.memory} {.spec.hard.limits\.cpu} {.spec.hard.limits\.memory'
expect 15 "LimitRange default requests" "100m 128Mi" jp quota-ns limitrange/defaults '.spec.limits[0].defaultRequest.cpu} {.spec.limits[0].defaultRequest.memory'
expect 15 "LimitRange default limits" "200m 256Mi" jp quota-ns limitrange/defaults '.spec.limits[0].default.cpu} {.spec.limits[0].default.memory'
expect 10 "quota-app declares no resources" "{}" bash -c "kubectl -n quota-ns get deploy quota-app -o json | jq -c '.spec.template.spec.containers[0].resources // {}'"
expect 20 "quota-app has 2 available pods" "2/2" jp quota-ns deploy/quota-app '.status.availableReplicas}/{.spec.replicas'
expect 20 "Pods received the defaults" "100m 256Mi" bash -c "kubectl -n quota-ns get pods -l app=quota-app -o jsonpath='{.items[0].spec.containers[0].resources.requests.cpu} {.items[0].spec.containers[0].resources.limits.memory}'"

finish
