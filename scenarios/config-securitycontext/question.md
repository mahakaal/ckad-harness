# Harden a Pod with securityContext

In namespace `secure-ns` create Pod `hardened` (container `app`, image `busybox:1.36`,
command `sleep 3600`):

- **Pod level**: run as user `1000`, group `3000`, filesystem group `2000`
- **Container level**: no privilege escalation, **read-only root filesystem**,
  drop **ALL** capabilities
- mount an `emptyDir` volume named `scratch` at `/tmp/data` so the app can still write there
