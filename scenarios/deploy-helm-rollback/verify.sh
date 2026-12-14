#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=deploy-helm-rollback

expect 20 "Deployment billing runs nginx:1.26" nginx:1.26 jp $NS deploy/billing '.spec.template.spec.containers[0].image'
check_sh 20 "Rolled back with helm (revision >= 4, deployed, values tag 1.26)" \
  "r=\$(helm -n $NS list -o json | jq -r '.[] | select(.name==\"billing\") | \"\(.revision) \(.status)\"'); set -- \$r; [ \"\${1:-0}\" -ge 4 ] && [ \"\$2\" = deployed ] && [ \"\$(helm -n $NS get values billing -o json | jq -r .image.tag)\" = 1.26 ]"
expect 25 "2/2 replicas ready on nginx:1.26" "nginx:1.26 2 2 2" jp $NS deploy/billing \
  '.spec.template.spec.containers[0].image} {.spec.replicas} {.status.updatedReplicas} {.status.readyReplicas'
expect 10 "No live pod uses the broken image" "0 2" bash -c \
  "kubectl -n $NS get pods -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null)] | \"\([.[] | select(.spec.containers[].image | test(\"1.99\"))] | length) \(length)\"'"
expect 25 "revision.txt contains 2" 2 bash -c "tr -d '[:space:]' < '$COURSE/revision.txt'"

finish
