#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# policy/v1beta1 -> policy/v1 and batch/v1beta1 -> batch/v1: same fields.
# autoscaling/v2beta1 -> autoscaling/v2: targetAverageUtilization becomes
# target: {type: Utilization, averageUtilization: N}.
F="$COURSE/legacy.yaml"
sed -i \
  -e 's#^apiVersion: policy/v1beta1#apiVersion: policy/v1#' \
  -e 's#^apiVersion: batch/v1beta1#apiVersion: batch/v1#' \
  -e 's#^apiVersion: autoscaling/v2beta1#apiVersion: autoscaling/v2#' \
  -e 's#^\( *\)targetAverageUtilization: \([0-9]*\)#\1target:\n\1  type: Utilization\n\1  averageUtilization: \2#' \
  "$F"
kubectl apply --dry-run=server -f "$F"
kubectl apply -f "$F"
wait_deploy observe-deprecated-api-pdb orders
