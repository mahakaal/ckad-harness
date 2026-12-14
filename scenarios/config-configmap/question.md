# ConfigMap as environment and as a file

In namespace `cm-ns`:

1. Create ConfigMap `app-settings` with the literal keys `LOG_LEVEL=debug` and
   `FEATURE_X=on`, plus the key `app.properties` taken from the file
   `/opt/course/config-configmap/app.properties`.
2. Create Pod `settings-pod` (image `busybox:1.36`, command `sleep 3600`) that
   - gets **all literal keys** of the ConfigMap as environment variables
     (`LOG_LEVEL`, `FEATURE_X`)
   - mounts **only** the key `app.properties` as the file `/etc/app/app.properties`
