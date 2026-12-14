#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-rollback-revision

kubectl apply -f - <<'YAML'
apiVersion: apps/v1
kind: Deployment
metadata:
  name: catalog
  namespace: deploy-rollback-revision
  annotations:
    kubernetes.io/change-cause: "initial release nginx:1.25"
spec:
  replicas: 3
  selector:
    matchLabels:
      app: catalog
  template:
    metadata:
      labels:
        app: catalog
    spec:
      containers:
      - name: catalog
        image: nginx:1.25
        env:
        - name: CACHE_TTL
          value: "0"
YAML
wait_deploy $NS catalog

# Each later revision changes the template and the change-cause in ONE patch, so
# the new ReplicaSet is created with the right annotation.
rev() { # <change-cause> <image> <ttl>
  kubectl -n $NS patch deployment catalog --type=strategic -p "$(cat <<JSON
{"metadata":{"annotations":{"kubernetes.io/change-cause":"$1"}},
 "spec":{"template":{"spec":{"containers":[{"name":"catalog","image":"$2","env":[{"name":"CACHE_TTL","value":"$3"}]}]}}}}
JSON
)"
  wait_deploy $NS catalog 180s
}
rev "enable response cache (CACHE_TTL=300)" nginx:1.26 300   # revision 2
rev "upgrade to nginx 1.27"                 nginx:1.27 300   # revision 3
rev "raise cache to CACHE_TTL=3600"         nginx:1.27 3600  # revision 4
rev "switch to alpine base image"           nginx:alpine 3600 # revision 5
