#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

helm -n helm-ns uninstall legacy-app
helm -n helm-ns install shop "$COURSE/charts/webapp" --set replicaCount=2
# --reuse-values keeps replicaCount=2 from the first install
helm -n helm-ns upgrade shop "$COURSE/charts/webapp" --reuse-values --set image.tag=1.27 --wait --timeout 120s
helm -n helm-ns list
