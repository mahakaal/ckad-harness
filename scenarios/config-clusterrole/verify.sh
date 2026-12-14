#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

SA=system:serviceaccount:audit-ns:auditor
expect 15 "ClusterRole pod-reader-ckad: get,list,watch pods" "get list watch pods" bash -c "kubectl get clusterrole pod-reader-ckad -o json | jq -r '[(.rules[0].verbs | sort | join(\" \")), (.rules[0].resources | join(\" \"))] | join(\" \")'"
expect 15 "ClusterRoleBinding auditor-pod-reader -> auditor" "pod-reader-ckad auditor audit-ns" jp - clusterrolebinding/auditor-pod-reader '.roleRef.name} {.subjects[0].name} {.subjects[0].namespace'
expect 20 "auditor can list pods in kube-system" yes kubectl auth can-i list pods -n kube-system --as=$SA
expect 15 "RoleBinding auditor-view uses ClusterRole view" "ClusterRole/view" jp audit-ns rolebinding/auditor-view '.roleRef.kind}/{.roleRef.name'
expect 20 "auditor can list configmaps in audit-ns" yes kubectl auth can-i list configmaps -n audit-ns --as=$SA
check_sh 15 "auditor cannot list configmaps in default" "kubectl -n audit-ns get rolebinding auditor-view >/dev/null && [ \"\$(kubectl auth can-i list configmaps -n default --as=$SA)\" = no ]"

finish
