# Fix a broken Ingress

Ingress `blog` in namespace `network-ingress-fix` (host `blog.ckad.local`) has been written
by hand and is broken. Fix the existing Ingress (keep its name and host) so that:

1. It uses the IngressClass **`network-ingress-fix-class`** (it already exists in the cluster).
2. Path `/` routes to the Service that serves the blog (`blog`) on its port named `http`.
3. Path `/admin` routes to Service `blog-admin` on its port named `admin`.
4. Both paths use pathType **`Prefix`**.

Every backend must reference a Service that exists in the namespace and a port (name or
number) that exists on that Service. Do not change the Services.

> No ingress controller is installed in this cluster: the Ingress object is what is graded.
