# Blue/green with a preview Service

In namespace `deploy-blue-green-preview`, Deployment `web-blue` (3 replicas,
`nginx:1.25`, pod labels `app=web,version=blue`) receives all traffic through
Service `web` (port 80).

1. Create Deployment **`web-green`** with **3 replicas** of image **`nginx:1.27`**,
   container name `web`, pod labels **`app=web,version=green`**.
2. Create Service **`web-preview`** (ClusterIP, port 80 -> 80) that selects
   **only** the green pods, so testers can check green before go-live.
3. When green is ready, switch Service **`web`** to the green pods only.

Keep `web-blue` running with 3 replicas (for a quick switch back). Do not delete
or recreate Service `web`.
