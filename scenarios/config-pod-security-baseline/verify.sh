#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=config-pod-security-baseline
L='.metadata.labels.pod-security\.kubernetes\.io'
expect 20 "enforce=baseline, enforce-version=latest" "baseline latest" jp - ns/$NS "$L/enforce} {$L/enforce-version"
expect 10 "warn=restricted, warn-version=latest" "restricted latest" jp - ns/$NS "$L/warn} {$L/warn-version"
expect 10 "audit=restricted, audit-version=latest" "restricted latest" jp - ns/$NS "$L/audit} {$L/audit-version"
check_sh 10 "Violating pod legacy-agent deleted" "[ \"\$(kubectl get ns $NS -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}')\" = baseline ] && ! kubectl -n $NS get pod legacy-agent >/dev/null 2>&1"
expect 5 "Compliant pod cache kept and running (baseline enforced)" "baseline Running" bash -c "echo \$(kubectl get ns $NS -o jsonpath='{.metadata.labels.pod-security\.kubernetes\.io/enforce}') \$(kubectl -n $NS get pod cache -o jsonpath='{.status.phase}')"
expect 20 "Pod web runs nginx:1.27" "nginx:1.27 Running" jp $NS pod/web '.spec.containers[0].image} {.status.phase'
expect_match 25 "A privileged pod is rejected (server dry-run)" 'violates PodSecurity "baseline:latest"' bash -c "kubectl -n $NS run psa-probe --image=busybox:1.36 --dry-run=server --overrides='{\"spec\":{\"containers\":[{\"name\":\"psa-probe\",\"image\":\"busybox:1.36\",\"securityContext\":{\"privileged\":true}}]}}' -- sleep 1 2>&1"

finish
