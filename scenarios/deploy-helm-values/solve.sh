#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-helm-values
CHART="$COURSE/charts/inventory"

# Defaults and their structure
helm show values "$CHART"

# 1. Only the values that differ from the defaults (quote "1.27" so it stays a string)
cat > "$COURSE/values-prod.yaml" <<'YAML'
replicaCount: 3
image:
  tag: "1.27"
config:
  logLevel: debug
YAML

# 2. Install with the values file
helm -n $NS install inventory "$CHART" -f "$COURSE/values-prod.yaml" --wait --timeout 120s

# 3. Render locally with the same inputs
helm template inventory "$CHART" -n $NS -f "$COURSE/values-prod.yaml" > "$COURSE/rendered.yaml"

# 4. User-supplied values of the release
helm -n $NS get values inventory > "$COURSE/user-values.yaml"
