# Static hostPath PersistentVolume and claim

1. Create a **PersistentVolume** `design-pv-static-data`:
   - capacity `200Mi`, access mode `ReadWriteOnce`, `storageClassName: manual`
   - reclaim policy `Retain`
   - `hostPath` `/mnt/design-pv-static` (type `DirectoryOrCreate`)
2. In namespace `design-pv-static` create a **PersistentVolumeClaim** `audit-claim` that
   requests `100Mi`, access mode `ReadWriteOnce`, storage class `manual`, and is bound
   **explicitly** to the volume `design-pv-static-data`.
3. In namespace `design-pv-static` create a Pod `audit-writer` (image `busybox:1.36`) that
   mounts the claim at `/audit` and runs:
   `sh -c "echo audit-started > /audit/audit.log; sleep 3600"`

PV and PVC must be `Bound` to each other and the file must end up on the node's disk.
