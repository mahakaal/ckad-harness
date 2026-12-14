# Debug with an ephemeral container

Pod `legacy-app` in namespace `observe-debug-ephemeral` has a container `app` whose
image (assume this) contains **no shell and no tools**, so `kubectl exec` is not an
option. Do not restart or recreate the pod.

1. Attach an **ephemeral debug container** named `debugger` with image `busybox:1.36`
   to the pod, targeting the process namespace of container `app`.
2. Using the debug container, read the file `/etc/app/build-id` from the filesystem
   of container `app` and write its content to
   `/opt/course/observe-debug-ephemeral/build-id.txt`.
3. Write the name of the process running as **PID 1** in container `app` (the command
   name only, e.g. `sleep`) to `/opt/course/observe-debug-ephemeral/process.txt`.
