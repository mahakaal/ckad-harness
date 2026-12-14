#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

check  10 "ServiceAccount deploy-bot exists" kubectl -n rbac-ns get sa deploy-bot
expect 15 "RoleBinding binds deploy-manager to deploy-bot" "Role/deploy-manager ServiceAccount/deploy-bot" jp rbac-ns rolebinding/deploy-bot-binding '.roleRef.kind}/{.roleRef.name} {.subjects[0].kind}/{.subjects[0].name'
check  15 "deploy-bot can update deployments" can_i rbac-ns deploy-bot update deployments.apps
check  10 "deploy-bot can watch deployments"  can_i rbac-ns deploy-bot watch deployments.apps
check_sh 15 "deploy-bot cannot delete deployments" "kubectl -n rbac-ns get sa deploy-bot >/dev/null && ! [ \"\$(kubectl auth can-i delete deployments.apps -n rbac-ns --as=system:serviceaccount:rbac-ns:deploy-bot)\" = yes ]"
check_sh 10 "deploy-bot cannot read secrets" "kubectl -n rbac-ns get sa deploy-bot >/dev/null && ! [ \"\$(kubectl auth can-i get secrets -n rbac-ns --as=system:serviceaccount:rbac-ns:deploy-bot)\" = yes ]"
expect 15 "Deployment bot uses deploy-bot" deploy-bot jp rbac-ns deploy/bot .spec.template.spec.serviceAccountName
expect 10 "Deployment bot is available" 1 jp rbac-ns deploy/bot .status.availableReplicas

finish
