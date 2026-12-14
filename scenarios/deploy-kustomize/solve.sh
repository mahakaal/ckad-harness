#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

cat > "$COURSE/overlays/prod/kustomization.yaml" <<'EOF'
apiVersion: kustomize.config.k8s.io/v1beta1
kind: Kustomization
resources:
- ../../base
namespace: kustomize-prod
replicas:
- name: api
  count: 3
images:
- name: nginx
  newTag: "1.27"
labels:
- pairs:
    env: prod
EOF
kubectl kustomize "$COURSE/overlays/prod"
kubectl apply -k "$COURSE/overlays/prod"
wait_deploy kustomize-prod api
