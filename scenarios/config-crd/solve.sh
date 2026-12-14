#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl api-resources --api-group=data.ckad.io
kubectl -n crd-ns apply -f - <<'EOF'
apiVersion: data.ckad.io/v1
kind: Backup
metadata:
  name: nightly
spec:
  schedule: "0 2 * * *"
  retentionDays: 7
EOF
kubectl -n crd-ns delete backup obsolete
echo bkp > "$COURSE/shortname.txt"
