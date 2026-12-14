# Logs of a multi-container pod

Pod `gateway` in namespace `observe-logs-multicontainer` runs three containers.

1. Write the complete log of container **`auth`** (and only that container) to
   `/opt/course/observe-logs-multicontainer/auth.log`.
2. Count the log lines of container **`proxy`** that contain the string `WARN`
   (case-sensitive). Write just that number to
   `/opt/course/observe-logs-multicontainer/proxy-warn-count.txt`.

Do not restart or modify the pod.
