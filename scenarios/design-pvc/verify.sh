#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 15 "PVC requests 50Mi" 50Mi jp storage-ns pvc/app-data .spec.resources.requests.storage
expect 10 "PVC is ReadWriteOnce on standard" "ReadWriteOnce standard" jp storage-ns pvc/app-data '.spec.accessModes[0]} {.spec.storageClassName'
expect 20 "PVC is Bound" Bound jp storage-ns pvc/app-data .status.phase
expect 20 "Pod mounts claim app-data" app-data jp storage-ns pod/data-writer '.spec.volumes[*].persistentVolumeClaim.claimName'
expect 10 "Mount path is /data" /data jp storage-ns pod/data-writer '.spec.containers[0].volumeMounts[0].mountPath'
check  25 "/data/started.txt exists" kubectl -n storage-ns exec data-writer -- test -s /data/started.txt

finish
