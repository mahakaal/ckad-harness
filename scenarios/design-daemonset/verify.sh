#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NODES=$(kubectl get nodes --no-headers | wc -l | tr -d ' ')
check  10 "DaemonSet node-monitor exists" kubectl -n agents get ds node-monitor
expect 10 "Container monitor uses busybox:1.36" "monitor busybox:1.36" jp agents ds/node-monitor '.spec.template.spec.containers[0].name} {.spec.template.spec.containers[0].image'
expect 15 "Requests cpu 10m / memory 16Mi" "10m 16Mi" jp agents ds/node-monitor '.spec.template.spec.containers[0].resources.requests.cpu} {.spec.template.spec.containers[0].resources.requests.memory'
expect 35 "One ready pod on each of the $NODES nodes" "$NODES/$NODES" jp agents ds/node-monitor '.status.numberReady}/{.status.desiredNumberScheduled'
check_sh 20 "Control-plane node keeps its taint" "kubectl get node $NODE_CP -o jsonpath='{.spec.taints[*].key}' | grep -q node-role.kubernetes.io/control-plane"
check_sh 10 "Pod label app=node-monitor" "kubectl -n agents get pods -l app=node-monitor --no-headers | grep -q ."

finish
