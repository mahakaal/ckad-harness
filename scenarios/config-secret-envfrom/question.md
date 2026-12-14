# Consume Secrets in several ways

Work in namespace `config-secret-envfrom`. The file
`/opt/course/config-secret-envfrom/db-password.txt` holds a database password.

1. Create a generic Secret `db-creds` with two keys:
   - `password`: the content of `db-password.txt` (from the file, key name `password`)
   - `username`: `app_user`
2. Create a Secret `regcred` of type `kubernetes.io/dockerconfigjson` for server
   `registry.ckad.local:5000`, username `ckad`, password `pull-me-42`.
3. Create a Pod `secret-app` that references `regcred` in `imagePullSecrets` and has two
   containers, both image `busybox:1.36` with command `sleep 3600`:
   - container `env`: gets **all** keys of `db-creds` as environment variables via `envFrom`
     (variables `password` and `username`, no prefix).
   - container `files`: mounts a volume built from `db-creds` at `/etc/creds`. The volume must
     contain **only** the key `password`, at the path `db/password` (so the file is
     `/etc/creds/db/password`), with file mode `0400` (`defaultMode`).
