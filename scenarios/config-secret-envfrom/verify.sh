#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=config-secret-envfrom
PW='Xq7-tR9!kLm2'
expect 10 "Secret db-creds: password from the file" "$PW" bash -c "kubectl -n $NS get secret db-creds -o jsonpath='{.data.password}' | base64 -d"
expect 5  "Secret db-creds: username=app_user" app_user bash -c "kubectl -n $NS get secret db-creds -o jsonpath='{.data.username}' | base64 -d"
expect 15 "Secret regcred: dockerconfigjson for registry.ckad.local:5000 / ckad" "kubernetes.io/dockerconfigjson ckad pull-me-42" bash -c "kubectl -n $NS get secret regcred -o json | jq -r '\"\(.type) \" + (.data[\".dockerconfigjson\"] | @base64d | fromjson | .auths[\"registry.ckad.local:5000\"] | \"\(.username) \(.password)\")'"
expect 10 "Pod secret-app uses imagePullSecrets regcred" regcred jp $NS pod/secret-app '.spec.imagePullSecrets[*].name'
expect 10 "Container env uses envFrom secretRef db-creds" db-creds jp $NS pod/secret-app '.spec.containers[?(@.name=="env")].envFrom[0].secretRef.name'
expect 10 "Container env sees password and username" "$PW app_user" bash -c "echo \$(kubectl -n $NS exec secret-app -c env -- printenv password) \$(kubectl -n $NS exec secret-app -c env -- printenv username)"
expect 10 "Volume: only key password at path db/password" '[{"key":"password","path":"db/password"}]' bash -c "kubectl -n $NS get pod secret-app -o json | jq -c '[.spec.volumes[] | select(.secret.secretName == \"db-creds\") | .secret.items[] | {key, path}]'"
expect 10 "Volume defaultMode is 0400" 256 bash -c "kubectl -n $NS get pod secret-app -o json | jq '.spec.volumes[] | select(.secret.secretName == \"db-creds\") | .secret.defaultMode'"
expect 15 "Container files reads /etc/creds/db/password" "$PW" kubectl -n $NS exec secret-app -c files -- cat /etc/creds/db/password
check_sh 5 "File mode is 400 and username is not mounted" "[ \"\$(kubectl -n $NS exec secret-app -c files -- stat -L -c %a /etc/creds/db/password)\" = 400 ] && kubectl -n $NS exec secret-app -c files -- sh -c '! test -e /etc/creds/username'"

finish
