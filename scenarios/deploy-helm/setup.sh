#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

mkdir -p "$COURSE/charts/webapp/templates"
cat > "$COURSE/charts/webapp/Chart.yaml" <<'EOF'
apiVersion: v2
name: webapp
description: A tiny web application chart for the CKAD simulator
type: application
version: 0.1.0
appVersion: "1.25"
EOF
cat > "$COURSE/charts/webapp/values.yaml" <<'EOF'
replicaCount: 1
image:
  repository: nginx
  tag: "1.25"
service:
  type: ClusterIP
  port: 80
EOF
cat > "$COURSE/charts/webapp/templates/deployment.yaml" <<'EOF'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
  labels:
    app.kubernetes.io/instance: {{ .Release.Name }}
spec:
  replicas: {{ .Values.replicaCount }}
  selector:
    matchLabels:
      app.kubernetes.io/instance: {{ .Release.Name }}
  template:
    metadata:
      labels:
        app.kubernetes.io/instance: {{ .Release.Name }}
    spec:
      containers:
      - name: web
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        ports:
        - containerPort: 80
EOF
cat > "$COURSE/charts/webapp/templates/service.yaml" <<'EOF'
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}
spec:
  type: {{ .Values.service.type }}
  selector:
    app.kubernetes.io/instance: {{ .Release.Name }}
  ports:
  - port: {{ .Values.service.port }}
    targetPort: 80
EOF

helm -n helm-ns install legacy-app "$COURSE/charts/webapp" --wait --timeout 120s
