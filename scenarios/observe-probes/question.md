# Add health probes

Deployment `frontend` in namespace `probes-ns` (container `nginx`) has no health
checks. Add to the container:

- a **startupProbe**: HTTP GET `/` on port `80`, `periodSeconds: 2`, `failureThreshold: 30`
- a **readinessProbe**: HTTP GET `/` on port `80`, `initialDelaySeconds: 3`, `periodSeconds: 5`
- a **livenessProbe**: TCP socket on port `80`, `periodSeconds: 10`, `failureThreshold: 3`

All replicas must become ready.
