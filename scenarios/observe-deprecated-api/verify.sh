#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

F="$COURSE/legacy.yaml"
check_sh 20 "File applies cleanly (server dry-run)" "kubectl apply --dry-run=server -f '$F' >/dev/null"
check_sh 10 "File still holds the 4 objects" "[ \$(grep -cE '^kind:' '$F') -eq 4 ]"
check_sh 10 "No removed API versions left" "! grep -Eq 'apiVersion: *(apps/v1beta[12]|extensions/v1beta1|networking.k8s.io/v1beta1|autoscaling/v2beta[12])' '$F'"
expect   20 "Deployment legacy-web available" "2/2" jp api-ns deploy/legacy-web '.status.availableReplicas}/{.spec.replicas'
expect   20 "Ingress routes / to legacy-web:80" "legacy-web 80 Prefix" jp api-ns ingress/legacy-web '.spec.rules[0].http.paths[0].backend.service.name} {.spec.rules[0].http.paths[0].backend.service.port.number} {.spec.rules[0].http.paths[0].pathType'
expect   20 "HPA legacy-web targets the Deployment (2-5, cpu 70%)" "legacy-web 2 5 70" jp api-ns hpa/legacy-web '.spec.scaleTargetRef.name} {.spec.minReplicas} {.spec.maxReplicas} {.spec.metrics[0].resource.target.averageUtilization'

finish
