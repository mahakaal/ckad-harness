#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

check_sh 20 "Release legacy-app is gone" "! helm -n helm-ns status legacy-app >/dev/null 2>&1"
expect   15 "Release shop is deployed" deployed bash -c "helm -n helm-ns list -o json | jq -r '.[] | select(.name==\"shop\") | .status'"
expect_match 15 "shop was upgraded (revision >= 2)" '^([2-9]|[1-9][0-9]+)$' bash -c "helm -n helm-ns list -o json | jq -r '.[] | select(.name==\"shop\") | .revision'"
expect   20 "Deployment shop runs nginx:1.27" nginx:1.27 jp helm-ns deploy/shop '.spec.template.spec.containers[0].image'
expect   30 "Deployment shop has 2 ready replicas" "2/2" jp helm-ns deploy/shop '.status.readyReplicas}/{.spec.replicas'

finish
