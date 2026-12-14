# Fix a CrashLoopBackOff

The pods of Deployment `status-page` in namespace `observe-crashloop` are in
`CrashLoopBackOff`.

The container should run BusyBox `httpd` in the foreground, listening on port
`8080` and serving the files of the directory `/var/www` (the container creates
`/var/www/index.html` at startup).

Use the container logs to find the mistake and fix the Deployment's command.
Do not change the image. Both replicas must run without restarts and Service
`status-page` (port 80) must answer from inside the namespace.
