# Explore custom resources

An operator installed several CustomResourceDefinitions and created custom resources in
the namespaces `config-crd-discover-red`, `config-crd-discover-green` and
`config-crd-discover-blue`.

1. Write the **plural names** of all resource types in the API group
   `config-crd-discover.ckad.io` to `/opt/course/config-crd-discover/resources.txt`,
   one per line, sorted alphabetically (plural name only, e.g. `foos`, without the group).
2. Write all objects of kind `Widget` (API group `config-crd-discover.ckad.io`) in **all
   namespaces** to `/opt/course/config-crd-discover/widgets.txt`, one per line in the format
   `<namespace>/<name>`, sorted alphabetically.
3. Change the Widget `gamma` in namespace `config-crd-discover-green`: set `spec.replicas`
   to `5`. Leave its other fields unchanged.
