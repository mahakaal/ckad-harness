#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-helm-rollback

CH="$COURSE/charts/billing"
mkdir -p "$CH/templates"
cat > "$CH/Chart.yaml" <<'YAML'
apiVersion: v2
name: billing
description: Billing service chart for the CKAD simulator
type: application
version: 1.0.0
YAML
cat > "$CH/values.yaml" <<'YAML'
replicaCount: 2
image:
  repository: nginx
  tag: "1.25"
YAML
cat > "$CH/templates/deployment.yaml" <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: {{ .Release.Name }}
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
      - name: billing
        image: "{{ .Values.image.repository }}:{{ .Values.image.tag }}"
        ports:
        - containerPort: 80
YAML

helm -n $NS install billing "$CH" --description "initial install nginx 1.25" --wait --timeout 120s
helm -n $NS upgrade billing "$CH" --set image.tag=1.26 --description "upgrade to nginx 1.26" --wait --timeout 120s
# revision 3: tag does not exist, pods end in ErrImagePull/ImagePullBackOff
helm -n $NS upgrade billing "$CH" --set image.tag=1.99-ckad-broken --description "upgrade to nginx 1.99"
