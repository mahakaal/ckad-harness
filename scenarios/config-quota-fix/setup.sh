#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n budget-ns create quota budget --hard=requests.cpu=500m,requests.memory=256Mi,limits.cpu=1,limits.memory=512Mi
kubectl -n budget-ns create deployment reporter --image=busybox:1.36 --replicas=3 -- sleep 3600
