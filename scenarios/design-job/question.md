# Run a parallel Job

In namespace `batch-work` create a **Job** named `checksum`:

- container name `worker`, image `busybox:1.36`
- command: `sh -c "echo processing chunk; sleep 2"`
- it must complete **4** times in total, running **2** pods in parallel
- retry a failed pod at most **2** times (`backoffLimit`)
- the Job must be terminated if it runs longer than **120** seconds

Wait until the Job has completed.
