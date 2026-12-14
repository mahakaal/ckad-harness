# Expose a Deployment three ways

Namespace `network-service-expose-types` runs Deployment `web` (nginx, container port 80,
pods labelled `app=web`) and an existing Service `web-legacy` (type `ClusterIP`, port `8080`
→ target port `80`).

1. Create a Service `web-internal` of type **ClusterIP** on port **8081** forwarding to
   container port **80**.
2. Create a Service `web-nodeport` of type **NodePort** on port **80** forwarding to container
   port **80**, using the fixed node port **31481**.
3. Change the existing Service `web-legacy` to type **NodePort** **in place** (do not delete
   and recreate it). Its port `8080` and target port `80` must stay the same; let Kubernetes
   choose the node port.

All three Services must select the pods of `web` and answer HTTP requests.
