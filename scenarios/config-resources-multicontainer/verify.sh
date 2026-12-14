#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=config-resources-multicontainer
R='"\(.requests.cpu)/\(.limits.cpu) \(.requests.memory)/\(.limits.memory)"'
expect 35 "Pod api has QoS class Guaranteed" Guaranteed jp $NS pod/api .status.qosClass
expect 20 "app: cpu 250m/250m, memory 128Mi/128Mi" "250m/250m 128Mi/128Mi" bash -c "kubectl -n $NS get pod api -o json | jq -r '.spec.containers[] | select(.name == \"app\") | .resources | $R'"
expect 20 "log-agent: cpu 50m/50m, memory 32Mi/32Mi" "50m/50m 32Mi/32Mi" bash -c "kubectl -n $NS get pod api -o json | jq -r '.spec.containers[] | select(.name == \"log-agent\") | .resources | $R'"
expect 25 "Guaranteed pod runs both containers with the original images" "Guaranteed app=nginx:1.27 log-agent=busybox:1.36 ready=true,true" bash -c "kubectl -n $NS get pod api -o json | jq -r '\"\(.status.qosClass) \([.spec.containers[] | \"\(.name)=\(.image)\"] | join(\" \")) ready=\([.status.containerStatuses[] | .ready] | map(tostring) | join(\",\"))\"'"

finish
