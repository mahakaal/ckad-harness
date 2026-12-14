#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=config-rbac-fix
check 15 "reporter can list configmaps" can_i $NS reporter list configmaps
check 10 "reporter can watch and get configmaps" bash -c "can_i $NS reporter watch configmaps && can_i $NS reporter get configmaps"
check 20 "reporter can get secrets" can_i $NS reporter get secrets
check_sh 10 "reporter can NOT list secrets" "can_i $NS reporter get secrets && ! can_i $NS reporter list secrets"
check_sh 5 "reporter can NOT delete configmaps" "can_i $NS reporter list configmaps && ! can_i $NS reporter delete configmaps"
expect 15 "RoleBinding reporter-binding binds only SA reporter" "ServiceAccount/reporter/config-rbac-fix" bash -c "kubectl -n $NS get rolebinding reporter-binding -o json | jq -r '[.subjects[] | \"\(.kind)/\(.name)/\(.namespace)\"] | join(\",\")'"
expect 10 "RoleBinding for reporter still references Role reporter-role" "reporter Role reporter-role" jp $NS rolebinding/reporter-binding '.subjects[0].name} {.roleRef.kind} {.roleRef.name'
expect 15 "Fixed in place: only reporter-role / reporter-binding exist" "reporter-role reporter-binding" bash -c "can_i $NS reporter list configmaps && echo \$(kubectl -n $NS get roles -o name | sed 's|.*/||') \$(kubectl -n $NS get rolebindings -o name | sed 's|.*/||')"

finish
