#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 35 "Deployment runs nginx:1.26 again" nginx:1.26 jp rollback-ns deploy/shop '.spec.template.spec.containers[0].image'
expect 25 "All 3 replicas of nginx:1.26 available" "nginx:1.26 3/3" jp rollback-ns deploy/shop '.spec.template.spec.containers[0].image} {.status.availableReplicas}/{.spec.replicas'
expect 15 "No running pod uses the broken image" 0 bash -c "kubectl -n rollback-ns get pods -o json | jq '[.items[] | select(.metadata.deletionTimestamp == null) | .spec.containers[].image | select(test(\"1.99\"))] | length'"
expect 25 "revision.txt contains 1" 1 cat "$COURSE/revision.txt"

finish
