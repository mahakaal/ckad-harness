#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=network-service-expose-types
NODE_IP_CMD="kubectl get node $NODE_WORKER -o jsonpath='{.status.addresses[?(@.type==\"InternalIP\")].address}'"

expect 10 "web-internal: ClusterIP 8081 -> 80, selects app=web" "ClusterIP 8081 80 web" jp $NS svc/web-internal '.spec.type} {.spec.ports[0].port} {.spec.ports[0].targetPort} {.spec.selector.app'
expect_match 10 "web-internal:8081 answers" "Welcome to nginx" bash -c "kubectl -n $NS get svc web-internal >/dev/null && { probe $NS http://web-internal:8081 || { sleep 3; probe $NS http://web-internal:8081; }; }"
expect 15 "web-nodeport: NodePort 80 -> 80, nodePort 31481, selects app=web" "NodePort 80 80 31481 web" jp $NS svc/web-nodeport '.spec.type} {.spec.ports[0].port} {.spec.ports[0].targetPort} {.spec.ports[0].nodePort} {.spec.selector.app'
expect_match 15 "Node port 31481 answers on the worker node" "Welcome to nginx" bash -c "ip=\$($NODE_IP_CMD); docker exec $NODE_WORKER curl -s -m 5 http://\$ip:31481"
expect 15 "web-legacy is NodePort, still 8080 -> 80" "NodePort 8080 80" jp $NS svc/web-legacy '.spec.type} {.spec.ports[0].port} {.spec.ports[0].targetPort'
check_sh 10 "web-legacy was changed in place (same object)" "[ \"\$(kubectl -n $NS get svc web-legacy -o jsonpath='{.spec.type}')\" = NodePort ] && [ \"\$(kubectl -n $NS get svc web-legacy -o jsonpath='{.metadata.uid}')\" = \"\$(cat '$COURSE/.web-legacy-uid')\" ]"
expect_match 15 "web-legacy answers on its node port" "Welcome to nginx" bash -c "np=\$(kubectl -n $NS get svc web-legacy -o jsonpath='{.spec.ports[0].nodePort}'); [ -n \"\$np\" ] || exit 1; ip=\$($NODE_IP_CMD); docker exec $NODE_WORKER curl -s -m 5 http://\$ip:\$np"
expect_match 10 "web-legacy:8080 still answers inside the cluster" "Welcome to nginx" bash -c "[ \"\$(kubectl -n $NS get svc web-legacy -o jsonpath='{.spec.type}')\" = NodePort ] && probe $NS http://web-legacy:8080"

finish
