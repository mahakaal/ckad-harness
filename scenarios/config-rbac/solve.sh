#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n rbac-ns create serviceaccount deploy-bot
kubectl -n rbac-ns create role deploy-manager --verb=get,list,watch,update,patch --resource=deployments.apps
kubectl -n rbac-ns create rolebinding deploy-bot-binding --role=deploy-manager --serviceaccount=rbac-ns:deploy-bot
kubectl -n rbac-ns set serviceaccount deployment bot deploy-bot
wait_deploy rbac-ns bot
