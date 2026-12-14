# Route traffic with an Ingress

Namespace `ing-ns` has Services `shop-frontend` (port 80) and `shop-api` (port 8080).

Create Ingress `shop` with ingress class `nginx` for the host `shop.ckad.local`:

- path `/` (type `Prefix`) → `shop-frontend` port 80
- path `/api` (type `Prefix`) → `shop-api` port 8080

> No ingress controller is installed in this cluster: the Ingress object is what is graded.
