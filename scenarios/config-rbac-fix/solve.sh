#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-rbac-fix
# Inspect: the Role lacks verbs/resources, the binding points to reporter-legacy
kubectl -n $NS describe role reporter-role
kubectl -n $NS describe rolebinding reporter-binding

# Fix the Role in place (same name)
kubectl -n $NS apply -f - <<'YAML'
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: reporter-role
rules:
- apiGroups: [""]
  resources: ["configmaps"]
  verbs: ["get", "list", "watch"]
- apiGroups: [""]
  resources: ["secrets"]
  verbs: ["get"]
YAML

# Fix the subjects of the binding (roleRef stays reporter-role)
kubectl -n $NS patch rolebinding reporter-binding --type=json \
  -p '[{"op":"replace","path":"/subjects","value":[{"kind":"ServiceAccount","name":"reporter","namespace":"config-rbac-fix"}]}]'

kubectl auth can-i list configmaps -n $NS --as=system:serviceaccount:$NS:reporter
