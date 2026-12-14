# Canary: weight by replicas, then promote

In namespace `deploy-canary-promote` the Service `checkout` (selector `app=checkout`)
sends traffic to two Deployments:

- `checkout-stable` (label `track=stable`), container `app`
- `checkout-canary` (label `track=canary`), container `app`, running the new version

Traffic is split by pod count only.

**Phase 1.** Run the Service with **10 pods in total**, of which **30%** are canary
pods. Write the replica counts you used to
`/opt/course/deploy-canary-promote/phase1.txt` in exactly this format:

```
stable=<n>
canary=<n>
```

**Phase 2.** The canary is healthy, promote it:

- `checkout-stable` must run the **same image and the same environment variables**
  as `checkout-canary`, with **10 replicas**.
- Scale `checkout-canary` to **0** replicas (do **not** delete it).
- Do not change the Service.

At the end the Service `checkout` must have 10 ready endpoints, all `track=stable`
pods running the promoted version.
