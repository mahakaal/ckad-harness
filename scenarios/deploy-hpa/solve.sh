#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-hpa

# 1. Utilization targets are percentages of the request: requests are mandatory
kubectl -n $NS set resources deployment/frontend -c web --requests=cpu=100m,memory=64Mi
wait_deploy $NS frontend 180s

# 2. autoscaling/v2 HPA with behavior (not available via kubectl autoscale flags)
kubectl apply -f - <<'YAML'
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: frontend
  namespace: deploy-hpa
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: frontend
  minReplicas: 2
  maxReplicas: 8
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 65
  behavior:
    scaleDown:
      stabilizationWindowSeconds: 120
YAML
kubectl -n $NS get hpa frontend
