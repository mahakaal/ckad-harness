# ClusterRole across namespaces

ServiceAccount `auditor` exists in namespace `audit-ns`.

1. Create ClusterRole `pod-reader-ckad` with `get`, `list` and `watch` on **pods**,
   and bind it with ClusterRoleBinding `auditor-pod-reader` so `auditor` can read
   pods in **every** namespace.
2. Additionally, give `auditor` read-only access to everything in `audit-ns` only,
   using the built-in ClusterRole **`view`** and a RoleBinding named `auditor-view`.

`auditor` must not be able to list configmaps in other namespaces.
