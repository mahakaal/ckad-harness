# Web server sidecar for a report generator

Deployment `reporter` in namespace `design-sidecar-classic` has a container `generator`
that writes an HTML report to `/out/index.html` on the `emptyDir` volume `reports`
every few seconds. Nobody can read it yet.

1. Add a **regular** sidecar container (in `spec.containers`, not an init container) to
   the Deployment:
   - name `server`, image `nginx:1.27`, container port `80`
   - mounts the existing volume `reports` **read-only** at `/usr/share/nginx/html`
2. Do not change the `generator` container.
3. Create a ClusterIP Service `reporter` in the same namespace that exposes the
   Deployment on port `80`.

The Deployment must be rolled out and `http://reporter` must return the generated report.
