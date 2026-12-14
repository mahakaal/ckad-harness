# ConfigMap from an env-file

The file `/opt/course/config-configmap-envfrom/app.env` contains application settings
in `KEY=VALUE` format.

In namespace `config-configmap-envfrom`:

1. Create a ConfigMap named `app-settings` from that file so that **every line becomes its
   own key** (`MODE`, `LOG_LEVEL`, `MAX_CONNECTIONS`). Do not edit the file.
2. Create a Pod named `envpod` with image `busybox:1.36` running the command `sleep 3600`.
   The container (name `envpod`) must receive **all** keys of `app-settings` as environment
   variables using `envFrom`, with every variable name prefixed by `APP_`
   (for example `APP_MODE`).
