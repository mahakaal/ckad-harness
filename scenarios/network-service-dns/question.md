# Cross-namespace Service DNS and a headless Service

Namespace `network-service-dns-backend` runs Deployment `catalog` (pods labelled `app=catalog`,
nginx on port 80) behind the ClusterIP Service `catalog` (port 80).

1. Write the **fully qualified DNS name** of Service `catalog` (cluster domain `cluster.local`)
   to `/opt/course/network-service-dns/fqdn.txt` (one line, no scheme, no port).
2. In namespace `network-service-dns-client` create a Pod named `checker` (image `busybox:1.36`)
   that runs `wget -qO- http://<that FQDN>` **once** and then keeps running with `sleep 3600`.
   Its logs must contain the nginx welcome page.
3. In namespace `network-service-dns-backend` create a **headless** Service named
   `catalog-headless` (port `80` → target port `80`, TCP) selecting `app=catalog`, so that
   its DNS name resolves directly to the IP addresses of the `catalog` pods.
