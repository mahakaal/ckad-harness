#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# apps/v1 Deployments need spec.selector; networking.k8s.io/v1 Ingress needs
# pathType and backend.service.{name,port}; HPA moves to autoscaling/v2.
cat > "$COURSE/legacy.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: legacy-web
  namespace: api-ns
spec:
  replicas: 2
  selector:
    matchLabels:
      app: legacy-web
  template:
    metadata:
      labels:
        app: legacy-web
    spec:
      containers:
      - name: web
        image: nginx:1.27
        resources:
          requests:
            cpu: 50m
---
apiVersion: v1
kind: Service
metadata:
  name: legacy-web
  namespace: api-ns
spec:
  selector:
    app: legacy-web
  ports:
  - port: 80
---
apiVersion: networking.k8s.io/v1
kind: Ingress
metadata:
  name: legacy-web
  namespace: api-ns
spec:
  rules:
  - host: legacy.ckad.local
    http:
      paths:
      - path: /
        pathType: Prefix
        backend:
          service:
            name: legacy-web
            port:
              number: 80
---
apiVersion: autoscaling/v2
kind: HorizontalPodAutoscaler
metadata:
  name: legacy-web
  namespace: api-ns
spec:
  scaleTargetRef:
    apiVersion: apps/v1
    kind: Deployment
    name: legacy-web
  minReplicas: 2
  maxReplicas: 5
  metrics:
  - type: Resource
    resource:
      name: cpu
      target:
        type: Utilization
        averageUtilization: 70
EOF
kubectl apply -f "$COURSE/legacy.yaml"
wait_deploy api-ns legacy-web
