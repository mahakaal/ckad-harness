#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=design-adapter
AD='.spec.containers[?(@.name=="adapter")]'
expect 10 "Pod has containers app and adapter" "app adapter" jp $NS pod/metrics-app '.spec.containers[*].name'
expect 10 "adapter uses busybox:1.36" busybox:1.36 jp $NS pod/metrics-app "$AD.image"
expect 15 "adapter mounts volume logs at /logs" "logs:/logs" jp $NS pod/metrics-app "$AD.volumeMounts[0].name}:{$AD.volumeMounts[0].mountPath"
expect 10 "Both containers are ready" "true true" jp $NS pod/metrics-app '.status.containerStatuses[*].ready'
check_sh 20 "formatted.log contains 'INFO: request served' (seen from the app container)" \
  "kubectl -n $NS exec metrics-app -c app -- cat /var/log/app/formatted.log | grep -qx 'INFO: request served'"
check_sh 15 "formatted.log contains 'WARN: slow response'" \
  "kubectl -n $NS exec metrics-app -c adapter -- cat /logs/formatted.log | grep -qx 'WARN: slow response'"
check_sh 10 "formatted.log has no raw '|' lines" \
  "out=\$(kubectl -n $NS exec metrics-app -c adapter -- cat /logs/formatted.log) && [ -n \"\$out\" ] && ! printf '%s\n' \"\$out\" | grep -q '|'"
check_sh 10 "formatted.log keeps up with app.log" "
  sleep 12
  raw=\$(kubectl -n $NS exec metrics-app -c app -- sh -c 'wc -l < /var/log/app/app.log') || exit 1
  fmt=\$(kubectl -n $NS exec metrics-app -c app -- sh -c 'wc -l < /var/log/app/formatted.log') || exit 1
  echo \"app.log \$raw lines, formatted.log \$fmt lines\"
  [ \"\$fmt\" -gt 0 ] && [ \$((raw - fmt)) -le 16 ]"

finish
