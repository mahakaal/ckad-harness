#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl apply -f - <<'EOF'
apiVersion: apiextensions.k8s.io/v1
kind: CustomResourceDefinition
metadata:
  name: backups.data.ckad.io
spec:
  group: data.ckad.io
  scope: Namespaced
  names:
    kind: Backup
    plural: backups
    singular: backup
    shortNames: ["bkp"]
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
            required: ["schedule", "retentionDays"]
            properties:
              schedule: {type: string}
              retentionDays: {type: integer, minimum: 1}
EOF
kubectl wait --for=condition=Established crd/backups.data.ckad.io --timeout=60s
kubectl -n crd-ns apply -f - <<'EOF'
apiVersion: data.ckad.io/v1
kind: Backup
metadata:
  name: obsolete
spec:
  schedule: "0 0 1 1 *"
  retentionDays: 1
EOF
