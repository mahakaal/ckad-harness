# Batch changes into one rollout

Deployment `api` in namespace `deploy-rollout-pause` runs 3 replicas of `nginx:1.25`
(container `api`). The team wants three changes shipped as **one single rollout**
(exactly one new ReplicaSet / revision):

1. **Pause** the rollout of Deployment `api`.
2. While it is paused, apply all of these changes to container `api`:
   - image `nginx:1.27`
   - resources: requests `cpu=50m,memory=64Mi`, limits `cpu=100m,memory=128Mi`
   - environment variable `APP_MODE=production`
3. **Resume** the rollout and wait until it is complete.

At the end the Deployment must not be paused, it must be at **revision 2**, and all
3 replicas must run the new pod template.
