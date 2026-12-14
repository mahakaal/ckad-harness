#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=design-sidecar-classic
SV='.spec.template.spec.containers[?(@.name=="server")]'
expect 15 "Deployment containers are generator and server" "generator server" jp $NS deploy/reporter '.spec.template.spec.containers[*].name'
expect 10 "server runs nginx:1.27 on port 80" "nginx:1.27 80" jp $NS deploy/reporter "$SV.image} {$SV.ports[0].containerPort"
expect 15 "server mounts reports at /usr/share/nginx/html" "reports:/usr/share/nginx/html" jp $NS deploy/reporter "$SV.volumeMounts[0].name}:{$SV.volumeMounts[0].mountPath"
expect 10 "The mount is read-only" true jp $NS deploy/reporter "$SV.volumeMounts[0].readOnly"
check_sh 5 "No init containers, generator unchanged" "
  kubectl -n $NS get deploy reporter -o json | jq -e '.spec.template.spec as \$s | (\$s.containers | length == 2)
    and ((\$s.initContainers // []) | length == 0)
    and (\$s.containers[] | select(.name == \"generator\") | .image == \"busybox:1.36\" and .volumeMounts[0].mountPath == \"/out\")' >/dev/null"
check_sh 15 "A running pod has both containers ready" "
  kubectl -n $NS get pods -l app=reporter -o json | jq -e '[.items[] | select(.metadata.deletionTimestamp == null)
    | select((.status.containerStatuses // []) | length == 2 and all(.ready))] | length >= 1' >/dev/null"
expect 10 "Service reporter: ClusterIP, port 80 -> app=reporter" "ClusterIP 80 reporter" jp $NS svc/reporter '.spec.type} {.spec.ports[0].port} {.spec.selector.app'
expect_match 20 "http://reporter returns the generated report" "daily report generated" probe $NS http://reporter

finish
