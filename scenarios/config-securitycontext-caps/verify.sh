#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=config-securitycontext-caps
expect 15 "Pod-level runAsUser 1000 / runAsGroup 3000" "1000 3000" jp $NS pod/net-tools '.spec.securityContext.runAsUser} {.spec.securityContext.runAsGroup'
expect 10 "Container app does not set runAsUser" "app:" bash -c "kubectl -n $NS get pod net-tools -o json | jq -r '.spec.containers[] | select(.name == \"app\") | \"app:\(.securityContext.runAsUser // \"\")\"'"
expect 10 "Container admin runAsUser 2000" 2000 jp $NS pod/net-tools '.spec.containers[?(@.name=="admin")].securityContext.runAsUser'
expect 15 "admin capabilities: drop ALL, add NET_ADMIN,SYS_TIME" "ALL|NET_ADMIN,SYS_TIME" bash -c "kubectl -n $NS get pod net-tools -o json | jq -r '.spec.containers[] | select(.name == \"admin\") | .securityContext.capabilities | \"\(.drop | sort | join(\",\"))|\(.add | sort | join(\",\"))\"'"
expect 10 "admin: privileged false, allowPrivilegeEscalation false" "false false" jp $NS pod/net-tools '.spec.containers[?(@.name=="admin")].securityContext.privileged} {.spec.containers[?(@.name=="admin")].securityContext.allowPrivilegeEscalation'
expect 15 "id -u in container app is 1000" 1000 kubectl -n $NS exec net-tools -c app -- id -u
expect 10 "id -u in container admin is 2000" 2000 kubectl -n $NS exec net-tools -c admin -- id -u
expect 5  "id -g in container admin is 3000" 3000 kubectl -n $NS exec net-tools -c admin -- id -g
# NET_ADMIN = bit 12, SYS_TIME = bit 25 -> bounding set 0x2001000
expect 10 "admin bounding set is exactly NET_ADMIN + SYS_TIME" 0000000002001000 bash -c "kubectl -n $NS exec net-tools -c admin -- grep CapBnd /proc/1/status | awk '{print \$2}'"

finish
