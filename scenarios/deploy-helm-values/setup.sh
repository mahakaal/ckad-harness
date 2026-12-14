#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

CH="$COURSE/charts/inventory"
mkdir -p "$CH/templates"
cat > "$CH/Chart.yaml" <<'YAML'
apiVersion: v2
name: inventory
description: Inventory service chart for the CKAD simulator
type: application
version: 0.2.0
appVersion: "1.25"
YAML
cat > "$CH/values.yaml" <<'YAML'
replicaCount: 1
image:
  repository: nginx
  tag: "1.25"
config:
  logLevel: info
  region: eu-west
service:
  port: 80
YAML
cat > "$CH/templates/configmap.yaml" <<'YAML'
apiVersion: v1
kind: ConfigMap
metadata:
  name: {{ .Release.Name }}-config
data:
  LOG_LEVEL: {{ .Values.config.logLevel | quote }}
  REGION: {{ .Values.config.region | quote }}
YAML
cat > "$CH/templates/deployment.yaml" <<'YAML'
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
      - name: inventory
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        envFrom:
        - configMapRef:
            name: {{ .Release.Name }}-config
        ports:
        - containerPort: 80
YAML
cat > "$CH/templates/service.yaml" <<'YAML'
apiVersion: v1
kind: Service
metadata:
  name: {{ .Release.Name }}
spec:
  selector:
    app.kubernetes.io/instance: {{ .Release.Name }}
  ports:
  - port: {{ .Values.service.port }}
    targetPort: 80
YAML
