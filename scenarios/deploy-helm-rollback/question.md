# Helm: roll back a failed upgrade

The Helm release **`billing`** in namespace **`deploy-helm-rollback`** was upgraded
recently and its pods no longer start.

1. Inspect the release history and find the **most recent revision whose pods
   worked**.
2. Roll the release back to that revision with Helm (do not uninstall it and do not
   edit the Deployment with kubectl).
3. Write only that revision number to
   `/opt/course/deploy-helm-rollback/revision.txt`.

Afterwards all 2 replicas of Deployment `billing` must be ready and no pod may
use the broken image.
