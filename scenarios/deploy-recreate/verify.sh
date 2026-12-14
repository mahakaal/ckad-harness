#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=deploy-recreate
C='.spec.template.spec.containers[?(@.name=="ledger")]'

expect 30 "Strategy type is Recreate" Recreate jp $NS deploy/ledger .spec.strategy.type
expect 25 "Container ledger runs nginx:1.26" nginx:1.26 jp $NS deploy/ledger "$C.image"
check_sh 15 "PVC ledger-data still mounted at /usr/share/nginx/html" \
  "[ \"\$(jp $NS deploy/ledger '$C.image')\" = nginx:1.26 ] && kubectl -n $NS get deploy ledger -o json | jq -e '
     (.spec.template.spec.volumes[] | select(.persistentVolumeClaim.claimName==\"ledger-data\") | .name) as \$v
     | [.spec.template.spec.containers[] | select(.name==\"ledger\") | .volumeMounts[] | select(.name==\$v and .mountPath==\"/usr/share/nginx/html\")] | length > 0' >/dev/null"
expect 30 "1/1 available replica on nginx:1.26 (rollout complete)" "nginx:1.26 1 1" jp $NS deploy/ledger \
  "$C.image} {.status.updatedReplicas} {.status.availableReplicas"

finish
