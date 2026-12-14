#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=network-service-named-port

expect 10 "Service metrics-app is ClusterIP selecting app=metrics-app" "ClusterIP metrics-app" jp $NS svc/metrics-app '.spec.type} {.spec.selector.app'
expect 20 "Port web: 8080/TCP -> targetPort named http" "8080 TCP http" bash -c "kubectl -n $NS get svc metrics-app -o json | jq -r '.spec.ports[] | select(.name==\"web\") | \"\(.port) \(.protocol) \(.targetPort)\"'"
expect 20 "Port prom: 9100/TCP -> targetPort named metrics" "9100 TCP metrics" bash -c "kubectl -n $NS get svc metrics-app -o json | jq -r '.spec.ports[] | select(.name==\"prom\") | \"\(.port) \(.protocol) \(.targetPort)\"'"
expect 10 "Exactly two Service ports" 2 bash -c "kubectl -n $NS get svc metrics-app -o json | jq '.spec.ports | length'"
expect_match 20 "metrics-app:8080 returns the nginx page" "Welcome to nginx" probe $NS http://metrics-app.$NS:8080
expect_match 20 "metrics-app:9100 returns the metrics text" "app_requests_total 42" probe $NS http://metrics-app.$NS:9100

finish
