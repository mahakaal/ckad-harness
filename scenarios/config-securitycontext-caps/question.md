# SecurityContext: users and capabilities

In namespace `config-securitycontext-caps` create a Pod named `net-tools` with two
containers, both image `busybox:1.36` running `sleep 3600`:

1. **Pod level**: run every container as user `1000` and group `3000`.
2. Container `app`: inherits the pod-level user (do not set `runAsUser` on it).
3. Container `admin`:
   - runs as user `2000` (overrides the pod level; group stays `3000`)
   - drops **all** capabilities and adds only `NET_ADMIN` and `SYS_TIME`
   - `privileged: false` and `allowPrivilegeEscalation: false`
