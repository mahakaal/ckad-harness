#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 20 "Pod runAsUser 1000 / runAsGroup 3000 / fsGroup 2000" "1000 3000 2000" jp secure-ns pod/hardened '.spec.securityContext.runAsUser} {.spec.securityContext.runAsGroup} {.spec.securityContext.fsGroup'
expect 15 "allowPrivilegeEscalation false" false jp secure-ns pod/hardened '.spec.containers[0].securityContext.allowPrivilegeEscalation'
expect 15 "readOnlyRootFilesystem true" true jp secure-ns pod/hardened '.spec.containers[0].securityContext.readOnlyRootFilesystem'
expect 15 "Capabilities drop ALL" ALL jp secure-ns pod/hardened '.spec.containers[0].securityContext.capabilities.drop[*]'
expect 10 "Process runs as 1000:3000" "1000:3000" kubectl -n secure-ns exec hardened -- sh -c 'echo $(id -u):$(id -g)'
check 15 "/tmp/data is writable" kubectl -n secure-ns exec hardened -- touch /tmp/data/ok
expect 10 "Root filesystem is read-only" readonly kubectl -n secure-ns exec hardened -- sh -c 'touch /should-fail 2>/dev/null && echo writable || echo readonly'

finish
