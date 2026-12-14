# Expose a Deployment

Deployment `echo` in namespace `svc-ns` runs nginx on container port `80`.

1. Create a **ClusterIP** Service `echo-svc` that listens on port **8080** and forwards
   to the pods' port 80.
2. Create a **NodePort** Service `echo-nodeport` on port 80 that is reachable on every
   node at port **30080**.

From inside the cluster `http://echo-svc.svc-ns:8080` must answer.
