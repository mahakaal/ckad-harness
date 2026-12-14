# Persist data with a PersistentVolumeClaim

In namespace `storage-ns`:

1. Create a **PersistentVolumeClaim** `app-data` requesting **50Mi**, access mode
   `ReadWriteOnce`, StorageClass `standard`.
2. Create a Pod `data-writer` (image `busybox:1.36`) that mounts the claim at `/data`
   and runs: `sh -c "date > /data/started.txt; sleep 3600"`.

The claim must be **Bound** and `/data/started.txt` must exist.
