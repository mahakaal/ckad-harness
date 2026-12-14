# Roll back to a specific revision

Deployment `catalog` in namespace `deploy-rollback-revision` has been updated
several times. Every revision carries a `kubernetes.io/change-cause` annotation.

Since the latest changes the cache behaves badly. Product owners want to return to
the state described by the change-cause **`enable response cache (CACHE_TTL=300)`**.

1. Roll `catalog` back to **exactly that revision** (not simply the previous one).
2. Write only the revision number you rolled back to into
   `/opt/course/deploy-rollback-revision/revision.txt`.

All 3 replicas must be available afterwards.
