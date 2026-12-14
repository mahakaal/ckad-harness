#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=config-pod-security-baseline
# 1. PSA labels (kubectl prints warnings for existing pods violating 'baseline')
kubectl label namespace $NS --overwrite \
  pod-security.kubernetes.io/enforce=baseline  pod-security.kubernetes.io/enforce-version=latest \
  pod-security.kubernetes.io/warn=restricted   pod-security.kubernetes.io/warn-version=latest \
  pod-security.kubernetes.io/audit=restricted  pod-security.kubernetes.io/audit-version=latest

# 2. legacy-agent is privileged -> violates baseline; cache is fine
kubectl -n $NS delete pod legacy-agent --grace-period=0 --force

# 3. A plain nginx pod is baseline-compliant (restricted only warns)
kubectl -n $NS run web --image=nginx:1.27
kubectl -n $NS wait --for=condition=Ready pod/web --timeout=120s
