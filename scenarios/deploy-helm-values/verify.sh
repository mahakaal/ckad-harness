#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=deploy-helm-values
CHART="$COURSE/charts/inventory"
V="$COURSE/values-prod.yaml"

# The values file is checked by rendering the chart with it
check_sh 15 "values-prod.yaml sets replicaCount 3, image.tag 1.27, config.logLevel debug" \
  "out=\$(helm template t '$CHART' -f '$V' 2>&1) && grep -q 'replicas: 3' <<<\"\$out\" && grep -q 'image: \"nginx:1.27\"' <<<\"\$out\" && grep -q 'LOG_LEVEL: \"debug\"' <<<\"\$out\""
expect 10 "Release inventory is deployed" deployed bash -c "helm -n $NS list -o json | jq -r '.[] | select(.name==\"inventory\") | .status'"
expect 15 "Release values: replicaCount=3 image.tag=1.27 config.logLevel=debug" "3 1.27 debug" bash -c \
  "helm -n $NS get values inventory -o json | jq -r '\"\(.replicaCount) \(.image.tag) \(.config.logLevel)\"'"
expect 15 "Deployment inventory: 3/3 ready on nginx:1.27" "nginx:1.27 3 3" jp $NS deploy/inventory \
  '.spec.template.spec.containers[0].image} {.spec.replicas} {.status.readyReplicas'
expect 5 "ConfigMap inventory-config has LOG_LEVEL=debug" debug jp $NS cm/inventory-config .data.LOG_LEVEL
check_sh 20 "rendered.yaml is the helm template output with the values file" \
  "f='$COURSE/rendered.yaml'; grep -q 'kind: Deployment' \$f && grep -q 'kind: Service' \$f && grep -q 'kind: ConfigMap' \$f && grep -q 'name: inventory\$' \$f && grep -q 'replicas: 3' \$f && grep -q 'image: \"nginx:1.27\"' \$f && grep -q 'LOG_LEVEL: \"debug\"' \$f"
check_sh 20 "user-values.yaml holds the helm get values output" \
  "f='$COURSE/user-values.yaml'; grep -Eq '^replicaCount: 3' \$f && grep -Eq '^  tag: \"?1\.27\"?' \$f && grep -Eq '^  logLevel: debug' \$f && ! grep -q 'region:' \$f"

finish
