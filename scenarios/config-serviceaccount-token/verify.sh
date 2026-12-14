#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=config-serviceaccount-token
expect 15 "ServiceAccount metrics-agent has automountServiceAccountToken=false" false jp $NS sa/metrics-agent .automountServiceAccountToken
expect 10 "Pod agent uses ServiceAccount metrics-agent and is Running" "metrics-agent Running" jp $NS pod/agent '.spec.serviceAccountName} {.status.phase'
expect 30 "Projected token: audience, expirationSeconds, path" "vault.ckad.io 3600 token" bash -c "kubectl -n $NS get pod agent -o json | jq -r '.spec.volumes[] | select(.name == \"vault-token\") | .projected.sources[] | select(.serviceAccountToken) | .serviceAccountToken | \"\(.audience) \(.expirationSeconds) \(.path)\"'"
expect 10 "Volume vault-token mounted at /var/run/secrets/vault" /var/run/secrets/vault jp $NS pod/agent '.spec.containers[0].volumeMounts[?(@.name=="vault-token")].mountPath'
check 15 "Token file exists in the container" kubectl -n $NS exec agent -- test -s /var/run/secrets/vault/token
# Decode the JWT payload (base64url without padding) and read its audience
expect 10 "Token audience claim is vault.ckad.io" vault.ckad.io bash -c "
  p=\$(kubectl -n $NS exec agent -- cat /var/run/secrets/vault/token | cut -d. -f2 | tr '_-' '/+')
  while [ \$(( \${#p} % 4 )) -ne 0 ]; do p=\"\$p=\"; done
  echo \"\$p\" | base64 -d | jq -r '.aud | if type == \"array\" then join(\",\") else . end'"
check_sh 10 "No default API token mounted" "kubectl -n $NS exec agent -- test -s /var/run/secrets/vault/token && kubectl -n $NS exec agent -- sh -c '! test -e /var/run/secrets/kubernetes.io/serviceaccount/token'"

finish
