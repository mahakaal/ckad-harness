# ResourceQuota and LimitRange

In namespace `quota-ns`:

1. Create ResourceQuota `team-quota` with hard limits: `pods: 5`, `requests.cpu: 1`,
   `requests.memory: 1Gi`, `limits.cpu: 2`, `limits.memory: 2Gi`.
2. Create LimitRange `defaults` so every container that does not declare resources gets
   requests `cpu: 100m`, `memory: 128Mi` and limits `cpu: 200m`, `memory: 256Mi`.
3. Create Deployment `quota-app` (image `nginx:1.27`, **2** replicas) **without** a
   `resources` section, and make sure both pods run.
