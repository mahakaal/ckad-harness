#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

cat > "$COURSE/legacy.yaml" <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: orders
  namespace: observe-deprecated-api-pdb
spec:
  replicas: 2
  selector:
    matchLabels:
      app: orders
  template:
    metadata:
      labels:
        app: orders
    spec:
      containers:
      - name: web
        image: nginx:1.27
        resources:
          requests:
            cpu: 50m
---
apiVersion: policy/v1beta1
kind: PodDisruptionBudget
metadata:
  name: orders-pdb
  namespace: observe-deprecated-api-pdb
spec:
  minAvailable: 1
  selector:
    matchLabels:
      app: orders
---
apiVersion: batch/v1beta1
kind: CronJob
metadata:
  name: orders-cleanup
  namespace: observe-deprecated-api-pdb
spec:
  schedule: "*/30 * * * *"
  successfulJobsHistoryLimit: 2
  jobTemplate:
    spec:
      template:
        spec:
          restartPolicy: OnFailure
          containers:
          - name: cleanup
            image: busybox:1.36
            command: ["sh", "-c", "echo cleaning old orders"]
---
apiVersion: autoscaling/v2beta1
kind: HorizontalPodAutoscaler
metadata:
  name: orders
  namespace: observe-deprecated-api-pdb
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: orders
  minReplicas: 2
  maxReplicas: 6
  metrics:
  - type: Resource
    resource:
      name: cpu
      targetAverageUtilization: 60
YAML
