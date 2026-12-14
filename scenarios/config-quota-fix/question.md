# Pods rejected by a ResourceQuota

Deployment `reporter` in namespace `budget-ns` should run **3** replicas, but no pod
is created. **Do not change the ResourceQuota.**

Give the `reporter` container requests `cpu: 100m`, `memory: 64Mi` and limits
`cpu: 200m`, `memory: 128Mi`, so that all 3 replicas run.
