#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl create clusterrole pod-reader-ckad --verb=get,list,watch --resource=pods
kubectl create clusterrolebinding auditor-pod-reader --clusterrole=pod-reader-ckad --serviceaccount=audit-ns:auditor
# a RoleBinding can reference a ClusterRole: the permissions then apply to that namespace only
kubectl -n audit-ns create rolebinding auditor-view --clusterrole=view --serviceaccount=audit-ns:auditor
