#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 10 "echo-svc is ClusterIP 8080 -> 80" "ClusterIP 8080 80" jp svc-ns svc/echo-svc '.spec.type} {.spec.ports[0].port} {.spec.ports[0].targetPort'
expect 10 "echo-svc selects app=echo" echo jp svc-ns svc/echo-svc .spec.selector.app
expect_match 25 "echo-svc answers inside the cluster" "Welcome to nginx" probe svc-ns http://echo-svc.svc-ns:8080
expect 15 "echo-nodeport is NodePort 30080" "NodePort 30080" jp svc-ns svc/echo-nodeport '.spec.type} {.spec.ports[0].nodePort'
expect 10 "echo-nodeport selects app=echo" echo jp svc-ns svc/echo-nodeport .spec.selector.app
expect_match 30 "Node port 30080 answers on a node" "Welcome to nginx" bash -c "ip=\$(kubectl get node $NODE_WORKER -o jsonpath='{.status.addresses[?(@.type==\"InternalIP\")].address}'); docker exec $NODE_WORKER curl -s -m 5 http://\$ip:30080"

finish
