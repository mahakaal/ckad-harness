#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=network-ingress-fix
P='.spec.rules[?(@.host=="blog.ckad.local")].http.paths'

# backend_ok <path>: the backend Service exists and has the referenced port (name or number)
backend_ok='
  b=$(kubectl -n '$NS' get ingress blog -o json | jq -c --arg p "$1" "[.spec.rules[] | select(.host==\"blog.ckad.local\") | .http.paths[] | select(.path==\$p)][0].backend.service")
  svc=$(jq -r ".name // empty" <<<"$b"); pname=$(jq -r ".port.name // empty" <<<"$b"); pnum=$(jq -r ".port.number // empty" <<<"$b")
  echo "backend=$b"
  [ -n "$svc" ] && kubectl -n '$NS' get svc "$svc" -o json | jq -e --arg n "$pname" --arg p "$pnum" "any(.spec.ports[]; (\$n != \"\" and .name == \$n) or (\$p != \"\" and (.port|tostring) == \$p))" >/dev/null'

expect 15 "Ingress class is network-ingress-fix-class and it exists" "network-ingress-fix-class network-ingress-fix-class" bash -c "c=\$(kubectl -n $NS get ingress blog -o jsonpath='{.spec.ingressClassName}'); echo \"\$c \$(kubectl get ingressclass \"\$c\" -o jsonpath='{.metadata.name}')\""
expect 20 "/ -> Service blog port http" "blog http" bash -c "kubectl -n $NS get ingress blog -o json | jq -r '.spec.rules[] | select(.host==\"blog.ckad.local\") | .http.paths[] | select(.path==\"/\") | .backend.service | \"\(.name) \(.port.name // ([.port.number] | map(select(. == 80)) | if length > 0 then \"http\" else .port.number end))\"'"
check_sh 10 "/ backend Service and port exist" "set -- /; $backend_ok"
expect 20 "/admin -> Service blog-admin port admin" "blog-admin admin" bash -c "kubectl -n $NS get ingress blog -o json | jq -r '.spec.rules[] | select(.host==\"blog.ckad.local\") | .http.paths[] | select(.path==\"/admin\") | .backend.service | \"\(.name) \(.port.name // ([.port.number] | map(select(. == 9090)) | if length > 0 then \"admin\" else .port.number end))\"'"
check_sh 10 "/admin backend Service and port exist" "set -- /admin; $backend_ok"
expect 20 "Both paths use pathType Prefix" "Prefix Prefix" jp $NS ingress/blog "$P[?(@.path==\"/\")].pathType} {$P[?(@.path==\"/admin\")].pathType"
expect 5 "Services unchanged (blog:http/80, blog-admin:admin/9090)" "http 80 admin 9090" bash -c "kubectl -n $NS get ingress blog -o jsonpath='{.spec.ingressClassName}' | grep -qx network-ingress-fix-class && echo \"\$(kubectl -n $NS get svc blog -o jsonpath='{.spec.ports[0].name} {.spec.ports[0].port}') \$(kubectl -n $NS get svc blog-admin -o jsonpath='{.spec.ports[0].name} {.spec.ports[0].port}')\""

finish
