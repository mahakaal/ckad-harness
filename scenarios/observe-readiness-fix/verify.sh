#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=observe-readiness-fix
P='.spec.template.spec.containers[0].readinessProbe.httpGet'
expect 25 "readinessProbe GET /index.html on port 80" "/index.html 80" jp $NS deploy/inventory "$P.path} {$P.port"
expect 15 "3/3 replicas ready with the fixed probe" "/index.html 3/3" jp $NS deploy/inventory "$P.path} {.status.readyReplicas}/{.spec.replicas"
expect 25 "Service inventory has 3 ready endpoints" 3 bash -c "kubectl -n $NS get endpointslices -l kubernetes.io/service-name=inventory -o json | jq '[.items[].endpoints[]? | select(.conditions.ready == true)] | length'"
check_sh 10 "Service unchanged (selector app=inventory, 80 -> 80)" "[ \"\$(kubectl -n $NS get svc inventory -o jsonpath='{.spec.selector.app} {.spec.ports[0].port} {.spec.ports[0].targetPort}')\" = 'inventory 80 80' ] && [ \"\$(kubectl -n $NS get deploy inventory -o jsonpath='{.status.readyReplicas}')\" = 3 ]"
expect_match 25 "http://inventory answers" "Welcome to nginx" probe $NS http://inventory

finish
