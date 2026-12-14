#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=config-quota-objects
expect 30 "Quota object-limits has the requested hard limits" "configmaps=4 persistentvolumeclaims=1 secrets=2 services=2 services.nodeports=0" bash -c "kubectl -n $NS get quota object-limits -o json | jq -r '.spec.hard | to_entries | sort_by(.key) | map(\"\(.key)=\(.value)\") | join(\" \")'"
expect 10 "ConfigMap app-config env=prod" prod jp $NS cm/app-config .data.env
expect 10 "Secret app-secret token=abc123" abc123 bash -c "kubectl -n $NS get secret app-secret -o jsonpath='{.data.token}' | base64 -d"
expect 10 "Service web is ClusterIP 80->80" "ClusterIP 80 80" jp $NS svc/web '.spec.type} {.spec.ports[0].port} {.spec.ports[0].targetPort'
expect_match 15 "nodeport-error.txt shows the quota rejection" 'exceeded quota: object-limits.*services\.nodeports' cat "$COURSE/nodeport-error.txt"
check_sh 10 "No NodePort Service exists (quota in place)" "kubectl -n $NS get quota object-limits >/dev/null && [ \"\$(kubectl -n $NS get svc -o json | jq '[.items[] | select(.spec.type == \"NodePort\" or .spec.type == \"LoadBalancer\")] | length')\" = 0 ]"
expect 15 "Quota usage: 1 service, 1 secret, 0 nodeports" "1 1 0" jp $NS quota/object-limits '.status.used.services} {.status.used.secrets} {.status.used.services\.nodeports'

finish
