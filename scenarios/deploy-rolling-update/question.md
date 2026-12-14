# Zero-downtime rolling update

Deployment `api` in namespace `rollout-ns` runs 4 replicas of `nginx:1.25`.

1. Configure its strategy so that during an update **at most 1 extra pod** is created
   and **no pod is ever unavailable**.
2. A new pod must be Ready for **3 seconds** before it counts as available.
3. Update the image to `nginx:1.26` and record the reason by setting the annotation
   `kubernetes.io/change-cause: "upgrade to 1.26"` on the Deployment.

The rollout must finish with all 4 replicas available.
