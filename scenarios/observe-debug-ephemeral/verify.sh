#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=observe-debug-ephemeral
EC='.spec.ephemeralContainers[?(@.name=="debugger")]'
expect 20 "Ephemeral container debugger uses busybox:1.36" busybox:1.36 jp $NS pod/legacy-app "$EC.image"
expect 20 "debugger targets container app" app jp $NS pod/legacy-app "$EC.targetContainerName"
expect 10 "Pod not restarted (app restarts 0, debugger attached)" "debugger 0" jp $NS pod/legacy-app "$EC.name} {.status.containerStatuses[?(@.name==\"app\")].restartCount"
check_sh 35 "build-id.txt matches /etc/app/build-id of app" "want=\$(kubectl -n $NS exec legacy-app -c app -- cat /etc/app/build-id) && [ -n \"\$want\" ] && [ \"\$(tr -d ' \n' < '$COURSE/build-id.txt')\" = \"\$want\" ]"
expect 15 "process.txt is nginx" nginx bash -c "tr -d ' \n' < '$COURSE/process.txt'"

finish
