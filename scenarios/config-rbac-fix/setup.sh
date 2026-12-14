#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-rbac-fix
kubectl -n $NS create serviceaccount reporter
kubectl -n $NS create serviceaccount reporter-legacy
# Broken on purpose: list/watch missing for configmaps, secrets missing
kubectl -n $NS create role reporter-role --verb=get --resource=configmaps
# Broken on purpose: bound to the wrong ServiceAccount
kubectl -n $NS create rolebinding reporter-binding --role=reporter-role --serviceaccount=$NS:reporter-legacy
kubectl -n $NS create deployment reporter --image=busybox:1.36 -- sleep 36000
kubectl -n $NS set serviceaccount deployment reporter reporter
wait_deploy $NS reporter
