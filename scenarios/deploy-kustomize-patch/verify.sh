#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin
NS=deploy-kustomize-patch
C='.spec.template.spec.containers[?(@.name=="api")]'

check_sh 5 "Overlay builds and base is unchanged" \
  "kubectl kustomize '$COURSE/app/overlays/prod' >/dev/null && ! grep -q -e namePrefix -e configMapGenerator -e resources: '$COURSE/app/base/deployment.yaml' && grep -q 'image: nginx:1.27' '$COURSE/app/base/deployment.yaml'"
check 10 "Deployment prod-api and Service prod-api exist" kubectl -n $NS get deploy/prod-api svc/prod-api
expect_match 15 "Generated ConfigMap prod-api-config-<hash> with LOG_LEVEL=warn FEATURE_SEARCH=on" '^prod-api-config-[a-z0-9]{10} warn on$' bash -c \
  "kubectl -n $NS get cm -o json | jq -r '.items[] | select(.metadata.name | startswith(\"prod-api-config-\")) | \"\(.metadata.name) \(.data.LOG_LEVEL) \(.data.FEATURE_SEARCH)\"' | tail -n1"
check_sh 15 "Container api uses envFrom the generated ConfigMap" \
  "cm=\$(jp $NS deploy/prod-api '$C.envFrom[*].configMapRef.name'); [[ \$cm =~ ^prod-api-config-[a-z0-9]{10}\$ ]] && kubectl -n $NS get cm \"\$cm\" >/dev/null"
expect 10 "Env APP_ENV=prod" prod jp $NS deploy/prod-api "$C.env[?(@.name==\"APP_ENV\")].value"
expect 15 "Resources requests 50m/64Mi, limits 200m/128Mi" "50m 64Mi 200m 128Mi" jp $NS deploy/prod-api \
  "$C.resources.requests.cpu} {$C.resources.requests.memory} {$C.resources.limits.cpu} {$C.resources.limits.memory"
expect 10 "prod-api: 2/2 ready (rollout complete)" "2 2 2" jp $NS deploy/prod-api '.spec.replicas} {.status.updatedReplicas} {.status.readyReplicas'
check_sh 20 "A running prod-api container sees LOG_LEVEL=warn and APP_ENV=prod" '
  ns=deploy-kustomize-patch
  pod=$(kubectl -n $ns get pods -l app=api -o json | jq -r "[.items[] | select(.metadata.deletionTimestamp == null and .status.phase == \"Running\")] | .[-1].metadata.name // empty")
  [ -n "$pod" ] && [ "$(kubectl -n $ns exec "$pod" -c api -- printenv LOG_LEVEL APP_ENV | paste -sd" ")" = "warn prod" ]'

finish
