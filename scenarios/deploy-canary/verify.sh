#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 15 "web-canary runs nginx:1.27" nginx:1.27 jp canary-ns deploy/web-canary '.spec.template.spec.containers[0].image'
expect 15 "Canary pods are labelled app=web,track=canary" "web canary" jp canary-ns deploy/web-canary '.spec.template.metadata.labels.app} {.spec.template.metadata.labels.track'
expect 15 "web-canary has 1 ready replica" 1 jp canary-ns deploy/web-canary .status.readyReplicas
expect 15 "web-stable still has 4 replicas" 4 jp canary-ns deploy/web-stable .spec.replicas
expect 10 "Service selector unchanged" '{"app":"web"}' jp canary-ns svc/web .spec.selector
expect_match 30 "Service web has 5 ready endpoints" '^5$' bash -c "kubectl -n canary-ns get endpointslices -l kubernetes.io/service-name=web -o json | jq '[.items[].endpoints[]? | select(.conditions.ready)] | length'"

finish
