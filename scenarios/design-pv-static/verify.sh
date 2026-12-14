#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=design-pv-static
PV=pv/design-pv-static-data
expect 10 "PV: 200Mi, ReadWriteOnce, class manual" "200Mi ReadWriteOnce manual" jp - $PV '.spec.capacity.storage} {.spec.accessModes[0]} {.spec.storageClassName'
expect 10 "PV: hostPath /mnt/design-pv-static (DirectoryOrCreate), Retain" "/mnt/design-pv-static DirectoryOrCreate Retain" jp - $PV '.spec.hostPath.path} {.spec.hostPath.type} {.spec.persistentVolumeReclaimPolicy'
expect 10 "PVC: 100Mi, ReadWriteOnce, class manual" "100Mi ReadWriteOnce manual" jp $NS pvc/audit-claim '.spec.resources.requests.storage} {.spec.accessModes[0]} {.spec.storageClassName'
expect 10 "PVC names the volume explicitly" design-pv-static-data jp $NS pvc/audit-claim .spec.volumeName
expect 20 "PV and PVC are Bound to each other" "Bound design-pv-static-data Bound audit-claim" bash -c "
  kubectl -n $NS get pvc audit-claim -o jsonpath='{.status.phase} {.spec.volumeName} ' &&
  kubectl get $PV -o jsonpath='{.status.phase} {.spec.claimRef.name}'"
expect 10 "Pod audit-writer mounts audit-claim at /audit and is ready" "audit-claim /audit true" jp $NS pod/audit-writer '.spec.volumes[0].persistentVolumeClaim.claimName} {.spec.containers[0].volumeMounts[0].mountPath} {.status.containerStatuses[0].ready'
expect 10 "/audit/audit.log in the pod says audit-started" audit-started kubectl -n $NS exec audit-writer -- cat /audit/audit.log
check_sh 20 "audit.log is on the node at /mnt/design-pv-static" "
  node=\$(kubectl -n $NS get pod audit-writer -o jsonpath='{.spec.nodeName}') && [ -n \"\$node\" ] &&
  docker exec \"\$node\" cat /mnt/design-pv-static/audit.log | grep -qx audit-started"

finish
