#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
O="$COURSE/app/overlays/prod"
mkdir -p "$O"

# Strategic-merge patch: identifies the base Deployment by kind + name,
# containers are merged by name. The ConfigMap is referenced by its generator
# name; kustomize rewrites it to prod-api-config-<hash>.
cat > "$O/deployment-patch.yaml" <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: api
spec:
  template:
    spec:
      containers:
      - name: api
        resources:
          requests:
            cpu: 50m
            memory: 64Mi
          limits:
            cpu: 200m
            memory: 128Mi
        env:
        - name: APP_ENV
          value: prod
        envFrom:
        - configMapRef:
            name: api-config
YAML

cat > "$O/kustomization.yaml" <<'YAML'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
namespace: deploy-kustomize-patch
namePrefix: prod-
configMapGenerator:
- name: api-config
  literals:
  - LOG_LEVEL=warn
  - FEATURE_SEARCH=on
patches:
- path: deployment-patch.yaml
YAML

kubectl kustomize "$O"          # preview
kubectl apply -k "$O"
wait_deploy deploy-kustomize-patch prod-api 180s
