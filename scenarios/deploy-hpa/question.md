# HorizontalPodAutoscaler with scale-down behavior

Deployment `frontend` in namespace `deploy-hpa` (container `web`) must scale
automatically on CPU usage.

1. Give container `web` resource **requests** of `cpu=100m` and `memory=64Mi`
   (no limits required).
2. Create an `autoscaling/v2` HorizontalPodAutoscaler named **`frontend`** that
   targets Deployment `frontend` with:
   - `minReplicas` **2**, `maxReplicas` **8**
   - a **Resource** metric on **cpu** with target **average utilization 65%**
   - scale-down behavior: **`stabilizationWindowSeconds: 120`**

No load test is needed.
