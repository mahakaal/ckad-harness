#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

G=config-crd-discover.ckad.io
# 1. Resource types of one API group (NAME column is the plural)
kubectl api-resources --api-group=$G
kubectl api-resources --api-group=$G --no-headers -o name | cut -d. -f1 | sort > "$COURSE/resources.txt"

# 2. All Widgets in all namespaces as namespace/name
kubectl get widgets.$G -A --no-headers \
  -o custom-columns=NS:.metadata.namespace,NAME:.metadata.name | awk '{print $1"/"$2}' | sort > "$COURSE/widgets.txt"

# 3. Change one field only (merge patch keeps spec.size)
kubectl -n config-crd-discover-green patch widgets.$G gamma --type=merge -p '{"spec":{"replicas":5}}'
