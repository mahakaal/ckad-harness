#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 20 "Selector matches the pods" "inventory backend" jp svcfix-ns svc/inventory '.spec.selector.app} {.spec.selector.tier'
expect 20 "Port 80 -> targetPort 80" "80 80" jp svcfix-ns svc/inventory '.spec.ports[0].port} {.spec.ports[0].targetPort'
expect 20 "Service has 2 ready endpoints" 2 bash -c "kubectl -n svcfix-ns get endpointslices -l kubernetes.io/service-name=inventory -o json | jq '[.items[].endpoints[]? | select(.conditions.ready)] | length'"
expect_match 30 "http://inventory.svcfix-ns answers" "Welcome to nginx" probe svcfix-ns http://inventory.svcfix-ns
expect 10 "Deployment untouched" "inventory backend" jp svcfix-ns deploy/inventory '.spec.template.metadata.labels.app} {.spec.template.metadata.labels.tier'

finish
