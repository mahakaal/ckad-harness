# Work with Secrets

In namespace `secret-ns`:

1. Create a generic Secret `db-credentials` with `user=admin` and `password=S3cr3t!`.
2. Create Pod `db-client` (image `busybox:1.36`, command `sleep 3600`) with
   - env `DB_USER` from key `user` and env `DB_PASSWORD` from key `password`
   - the whole Secret mounted **read-only** at `/etc/db-credentials`
3. The Secret `api-token` already exists. Write its **decoded** `token` value to
   `/opt/course/config-secret/token.txt`.
