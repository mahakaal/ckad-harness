#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

check    10 "Overlay builds (kubectl kustomize)" kubectl kustomize "$COURSE/overlays/prod"
check_sh 10 "Overlay references ../../base" "grep -q '\.\./\.\./base' '$COURSE/overlays/prod/kustomization.yaml'"
check_sh 10 "Base left unchanged" "grep -q 'image: nginx:1.25' '$COURSE/base/deployment.yaml' && grep -q 'replicas: 1' '$COURSE/base/deployment.yaml'"
expect   15 "Deployment api has 3 replicas in kustomize-prod" 3 jp kustomize-prod deploy/api .spec.replicas
expect   15 "Image is nginx:1.27" nginx:1.27 jp kustomize-prod deploy/api '.spec.template.spec.containers[0].image'
expect   15 "Deployment api labelled env=prod" prod jp kustomize-prod deploy/api .metadata.labels.env
expect   10 "Service api labelled env=prod" prod jp kustomize-prod svc/api .metadata.labels.env
expect   15 "All 3 replicas ready" 3 jp kustomize-prod deploy/api .status.readyReplicas

finish
