#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

G=config-crd-discover.ckad.io
# Cluster-scoped leftovers from a previous run
kubectl delete crd widgets.$G gadgets.$G gizmos.$G sprockets.config-crd-discover-other.ckad.io --ignore-not-found --wait=true

crd() { # crd <group> <Kind> <plural> <short>
  kubectl apply -f - <<YAML
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: $3.$1
spec:
  group: $1
  scope: Namespaced
  names: {kind: $2, plural: $3, singular: $(echo "$2" | tr 'A-Z' 'a-z'), shortNames: ["$4"]}
  versions:
  - name: v1
    served: true
    storage: true
    schema:
      openAPIV3Schema:
        type: object
        properties:
          spec:
            type: object
            properties:
              size: {type: string}
              replicas: {type: integer, minimum: 0}
YAML
}
crd $G Widget widgets wdg
crd $G Gadget gadgets gdg
crd $G Gizmo gizmos gzm
crd config-crd-discover-other.ckad.io Sprocket sprockets spk
kubectl wait --for=condition=Established crd/widgets.$G crd/gadgets.$G crd/gizmos.$G crd/sprockets.config-crd-discover-other.ckad.io --timeout=60s

obj() { # obj <ns> <Kind> <name> <size> <replicas> [group]
  kubectl -n "$1" apply -f - <<YAML
apiVersion: ${6:-$G}/v1
kind: $2
metadata:
  name: $3
spec:
  size: $4
  replicas: $5
YAML
}
# Discovery can lag right after the CRDs become Established
for i in $(seq 1 20); do kubectl get widgets.$G -A >/dev/null 2>&1 && break; sleep 1; done
obj config-crd-discover-red   Widget alpha small 1
obj config-crd-discover-red   Widget beta large 3
obj config-crd-discover-green Widget gamma medium 1
obj config-crd-discover-blue  Widget delta small 2
obj config-crd-discover-blue  Gadget epsilon large 1
obj config-crd-discover-green Gizmo zeta small 1
obj config-crd-discover-red   Sprocket widget-like small 1 config-crd-discover-other.ckad.io
