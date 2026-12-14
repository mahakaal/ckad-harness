#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 20 "Init container prepare uses busybox:1.36" "prepare busybox:1.36" jp init-ns pod/web '.spec.initContainers[0].name} {.spec.initContainers[0].image'
expect 15 "Container nginx uses nginx:1.27" "nginx nginx:1.27" jp init-ns pod/web '.spec.containers[0].name} {.spec.containers[0].image'
expect 15 "Volume html is an emptyDir" "{}" jp init-ns pod/web '.spec.volumes[?(@.name=="html")].emptyDir'
expect 10 "nginx mounts html at /usr/share/nginx/html" "/usr/share/nginx/html" jp init-ns pod/web '.spec.containers[0].volumeMounts[?(@.name=="html")].mountPath'
expect 10 "Pod is Ready" True jp init-ns pod/web '.status.conditions[?(@.type=="Ready")].status'
check_sh 30 "nginx serves Hello CKAD" "kubectl -n init-ns exec web -c nginx -- curl -s localhost | grep -q 'Hello CKAD'"

finish
