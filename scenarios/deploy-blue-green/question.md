# Blue/green deployment

In namespace `bluegreen-ns`, Service `app` points at Deployment `app-blue`
(pods labelled `app=myapp,version=blue`, image `nginx:1.25`).

1. Create Deployment `app-green`: 2 replicas, image `nginx:1.26`, pod labels
   `app=myapp,version=green`.
2. When all green pods are ready, switch Service `app` to the green pods only.
3. Scale `app-blue` to **0** replicas but keep the Deployment for a quick rollback.
