#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/kit.sh"

kubectl delete clusterrole pod-reader-ckad --ignore-not-found
kubectl delete clusterrolebinding auditor-pod-reader --ignore-not-found
