#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=deploy-rollback-revision
C='.spec.template.spec.containers[?(@.name=="catalog")]'

expect 25 "Deployment runs nginx:1.26 again" nginx:1.26 jp $NS deploy/catalog "$C.image"
expect 20 "CACHE_TTL is 300" 300 jp $NS deploy/catalog "$C.env[?(@.name==\"CACHE_TTL\")].value"
expect 10 "Rolled back with rollout undo (revision 2 is now revision 6)" 6 jp $NS deploy/catalog '.metadata.annotations.deployment\.kubernetes\.io/revision'
expect 20 "All 3 replicas available on nginx:1.26" "nginx:1.26 3 3" jp $NS deploy/catalog "$C.image} {.status.updatedReplicas} {.status.availableReplicas"
expect 25 "revision.txt contains 2" 2 bash -c "tr -d '[:space:]' < '$COURSE/revision.txt'"

finish
