# Recreate strategy

Deployment `ledger` in namespace `deploy-recreate` mounts the `ReadWriteOnce`
PersistentVolumeClaim `ledger-data`. The application must never run two pods at the
same time, but the Deployment still uses the default `RollingUpdate` strategy.

1. Change the update strategy of `ledger` to **`Recreate`**.
2. Then update container `ledger` to image **`nginx:1.26`**.

The volume `ledger-data` must stay mounted at `/usr/share/nginx/html`, and the
Deployment must end with 1 available replica running `nginx:1.26`.
