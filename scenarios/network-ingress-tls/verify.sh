#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=network-ingress-tls
P='.spec.rules[?(@.host=="portal.ckad.local")].http.paths'

expect 10 "Ingress portal uses class nginx" nginx jp $NS ingress/portal .spec.ingressClassName
expect 20 "TLS for portal.ckad.local with Secret portal-tls" "portal.ckad.local portal-tls" bash -c "kubectl -n $NS get ingress portal -o json | jq -r '.spec.tls[]? | select(.hosts | index(\"portal.ckad.local\")) | \"portal.ckad.local \(.secretName)\"'"
expect 20 "/ (Prefix) -> portal-web:80" "Prefix portal-web 80" jp $NS ingress/portal "$P[?(@.path==\"/\")].pathType} {$P[?(@.path==\"/\")].backend.service.name} {$P[?(@.path==\"/\")].backend.service.port.number"
expect 25 "/healthz (Exact) -> portal-health:8080" "Exact portal-health 8080" jp $NS ingress/portal "$P[?(@.path==\"/healthz\")].pathType} {$P[?(@.path==\"/healthz\")].backend.service.name} {$P[?(@.path==\"/healthz\")].backend.service.port.number"
expect 20 "Default backend -> portal-default:80" "portal-default 80" jp $NS ingress/portal '.spec.defaultBackend.service.name} {.spec.defaultBackend.service.port.number'
expect 5 "Exactly two paths" 2 bash -c "kubectl -n $NS get ingress portal -o json | jq '.spec.rules | map(.http.paths | length) | add'"

finish
