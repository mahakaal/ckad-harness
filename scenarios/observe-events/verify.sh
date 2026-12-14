#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=observe-events
expect 20 "reason.txt is FailedMount" FailedMount bash -c "tr -d ' \n' < '$COURSE/reason.txt'"
expect 20 "missing.txt names reporter-api-credentials" reporter-api-credentials bash -c "tr -d ' \n' < '$COURSE/missing.txt'"
expect 20 "Secret reporter-api-credentials has api-token=ckad-2026" ckad-2026 bash -c "kubectl -n $NS get secret reporter-api-credentials -o jsonpath='{.data.api-token}' | base64 -d"
expect 10 "Deployment still mounts Secret reporter-api-credentials" "reporter-api-credentials 1" bash -c "kubectl -n $NS get deploy reporter -o json | jq -r '\"\([.spec.template.spec.volumes[] | select(.name==\"creds\") | .secret.secretName] | join(\",\")) \(.status.availableReplicas // 0)\"'"
expect 30 "reporter pod running and reads the token" ckad-2026 bash -c "p=\$(kubectl -n $NS get pods -l app=reporter -o json | jq -r '[.items[] | select(.metadata.deletionTimestamp == null and .status.phase == \"Running\")][0].metadata.name // empty'); [ -n \"\$p\" ] && kubectl -n $NS exec \"\$p\" -- cat /etc/reporter/creds/api-token"

finish
