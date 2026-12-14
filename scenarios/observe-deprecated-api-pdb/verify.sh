#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=observe-deprecated-api-pdb
F="$COURSE/legacy.yaml"
check_sh 20 "File applies cleanly (server dry-run)" "kubectl apply --dry-run=server -f '$F' >/dev/null"
check_sh 10 "No removed API versions left, still 4 objects" "! grep -Eq 'apiVersion: *(policy/v1beta1|batch/v1beta1|autoscaling/v2beta[12])' '$F' && [ \$(grep -cE '^kind:' '$F') -eq 4 ]"
expect   15 "Deployment orders available" "2/2" jp $NS deploy/orders '.status.availableReplicas}/{.spec.replicas'
expect   20 "PDB orders-pdb: minAvailable 1 for app=orders" "1 orders" jp $NS pdb/orders-pdb '.spec.minAvailable} {.spec.selector.matchLabels.app'
expect   15 "CronJob orders-cleanup keeps schedule and history" "*/30 * * * * 2" jp $NS cronjob/orders-cleanup '.spec.schedule} {.spec.successfulJobsHistoryLimit'
expect   20 "HPA orders targets the Deployment (2-6, cpu 60%)" "orders 2 6 cpu Utilization 60" jp $NS hpa/orders '.spec.scaleTargetRef.name} {.spec.minReplicas} {.spec.maxReplicas} {.spec.metrics[0].resource.name} {.spec.metrics[0].resource.target.type} {.spec.metrics[0].resource.target.averageUtilization'

finish
