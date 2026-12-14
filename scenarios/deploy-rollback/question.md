# Roll back a broken rollout

Someone updated Deployment `shop` in namespace `rollback-ns` and the new pods do
not start.

1. Roll the Deployment back to the **last revision that worked**.
2. Find the revision number in which `shop` ran image `nginx:1.25` and write just
   that number to `/opt/course/deploy-rollback/revision.txt`.

All replicas must be available and no pod may use the broken image.
