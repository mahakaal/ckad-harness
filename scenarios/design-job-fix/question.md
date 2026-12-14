# Fix and recreate a failed Job

The Job `db-migrate` in namespace `design-job-fix` has failed (its backoff limit was
reached). Find out why, then **delete it and re-create it** with the same name so that:

- it uses image `busybox:1.36` and keeps the container name `migrate`
- the container runs `sh -c` and prints exactly `schema v42 applied` (fix the broken command)
- `backoffLimit` is `2`
- `ttlSecondsAfterFinished` is `600`

The new Job must **complete** successfully without any failed pod.
