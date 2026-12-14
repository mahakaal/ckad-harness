#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=deploy-hpa
C='.spec.template.spec.containers[?(@.name=="web")]'

expect 15 "Container web requests cpu=100m memory=64Mi" "100m 64Mi" jp $NS deploy/frontend "$C.resources.requests.cpu} {$C.resources.requests.memory"
check_sh 10 "Pods with the new requests are rolled out and ready" \
  "[ \"\$(jp $NS deploy/frontend '$C.resources.requests.cpu')\" = 100m ] && kubectl -n $NS rollout status deploy/frontend --timeout=60s >/dev/null && [ \"\$(jp $NS deploy/frontend .status.readyReplicas)\" -ge 2 ]"
expect 15 "HPA frontend targets Deployment frontend" "Deployment frontend" jp $NS hpa.v2.autoscaling/frontend '.spec.scaleTargetRef.kind} {.spec.scaleTargetRef.name'
expect 15 "minReplicas 2, maxReplicas 8" "2 8" jp $NS hpa.v2.autoscaling/frontend '.spec.minReplicas} {.spec.maxReplicas'
expect 25 "CPU Resource metric, Utilization 65%" "Resource cpu Utilization 65" jp $NS hpa.v2.autoscaling/frontend \
  '.spec.metrics[?(@.type=="Resource")].type} {.spec.metrics[?(@.type=="Resource")].resource.name} {.spec.metrics[?(@.type=="Resource")].resource.target.type} {.spec.metrics[?(@.type=="Resource")].resource.target.averageUtilization'
expect 20 "scaleDown stabilizationWindowSeconds 120" 120 jp $NS hpa.v2.autoscaling/frontend '.spec.behavior.scaleDown.stabilizationWindowSeconds'

finish
