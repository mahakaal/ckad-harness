# Container killed for memory

The pod of Deployment `cruncher` in namespace `observe-oom` (container `worker`)
keeps restarting.

1. Find the reason why the container was last terminated and write it (the single
   word shown as `Reason`) to `/opt/course/observe-oom/reason.txt`.
2. The workload needs about 200Mi of memory. Raise the container's memory **limit**
   to `320Mi`. Keep the memory **request** at `64Mi` and do not change the command.

The Deployment's pod must then run without restarts.
