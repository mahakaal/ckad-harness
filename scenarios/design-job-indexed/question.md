# Indexed Job that processes shards

In namespace `design-job-indexed` create a **Job** `shard-processor`:

- image `busybox:1.36`, container name `worker`
- **completion mode `Indexed`**, `completions: 3`, `parallelism: 3`, `backoffLimit: 2`
- each pod runs `sh -c` with a command that prints exactly
  `processing shard <index>` (e.g. `processing shard 0`), where `<index>` is the pod's
  completion index taken from the environment variable `JOB_COMPLETION_INDEX`.

The Job must **complete** with 3 succeeded pods.
