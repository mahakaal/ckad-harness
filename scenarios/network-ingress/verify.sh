#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

P='.spec.rules[0].http.paths'
expect 15 "Ingress class nginx" nginx jp ing-ns ingress/shop .spec.ingressClassName
expect 15 "Host shop.ckad.local" shop.ckad.local jp ing-ns ingress/shop '.spec.rules[0].host'
expect 30 "/ (Prefix) -> shop-frontend:80" "Prefix shop-frontend 80" jp ing-ns ingress/shop "$P[?(@.path==\"/\")].pathType} {$P[?(@.path==\"/\")].backend.service.name} {$P[?(@.path==\"/\")].backend.service.port.number"
expect 30 "/api (Prefix) -> shop-api:8080" "Prefix shop-api 8080" jp ing-ns ingress/shop "$P[?(@.path==\"/api\")].pathType} {$P[?(@.path==\"/api\")].backend.service.name} {$P[?(@.path==\"/api\")].backend.service.port.number"
expect 10 "Exactly two paths" 2 bash -c "kubectl -n ing-ns get ingress shop -o json | jq '.spec.rules | map(.http.paths | length) | add'"

finish
