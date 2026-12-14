# Exec readiness and HTTP liveness probes

Deployment `checkout` in namespace `observe-probes-exec` (container `app`) needs
about 10 seconds to warm up. When it is ready to take traffic, it creates the file
`/tmp/ready`. It has no probes yet.

Add to container `app`:

- a **readinessProbe** that runs the command `cat /tmp/ready`,
  with `initialDelaySeconds: 5` and `periodSeconds: 3`
- a **livenessProbe**: HTTP GET on path `/` port `80`,
  with `initialDelaySeconds: 15`, `periodSeconds: 10` and `failureThreshold: 4`

Do not change the command of the container. All 2 replicas must become ready
without restarts.
