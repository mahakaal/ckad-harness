#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n secret-ns create secret generic api-token --from-literal=token="tk-$(date +%s | tail -c 6)-ckad"
