#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 15 "app-green runs nginx:1.26" nginx:1.26 jp bluegreen-ns deploy/app-green '.spec.template.spec.containers[0].image'
expect 15 "app-green has 2 ready replicas" 2 jp bluegreen-ns deploy/app-green .status.readyReplicas
expect 30 "Service app selects the green pods" "myapp green" jp bluegreen-ns svc/app '.spec.selector.app} {.spec.selector.version'
expect 15 "app-blue scaled to 0 and kept" 0 jp bluegreen-ns deploy/app-blue .spec.replicas
check_sh 25 "Service endpoints are green pods only" "ips=\$(kubectl -n bluegreen-ns get endpointslices -l kubernetes.io/service-name=app -o jsonpath='{.items[*].endpoints[*].addresses[*]}'); green=\$(kubectl -n bluegreen-ns get pods -l version=green -o jsonpath='{.items[*].status.podIP}'); [ -n \"\$ips\" ] && [ \"\$(tr ' ' '\n' <<<\"\$ips\" | sort)\" = \"\$(tr ' ' '\n' <<<\"\$green\" | sort)\" ]"

finish
