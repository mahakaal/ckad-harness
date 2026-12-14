#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 15 "Secret db-credentials user/password" "admin S3cr3t!" bash -c "echo \$(kubectl -n secret-ns get secret db-credentials -o jsonpath='{.data.user}' | base64 -d) \$(kubectl -n secret-ns get secret db-credentials -o jsonpath='{.data.password}' | base64 -d)"
expect 20 "DB_USER / DB_PASSWORD in the container" "admin S3cr3t!" kubectl -n secret-ns exec db-client -- sh -c 'echo $DB_USER $DB_PASSWORD'
expect 15 "Secret mounted at /etc/db-credentials" "password user" bash -c "kubectl -n secret-ns exec db-client -- ls /etc/db-credentials | tr '\n' ' ' | sed 's/ $//'"
expect 15 "Mount is read-only" true jp secret-ns pod/db-client '.spec.containers[0].volumeMounts[?(@.mountPath=="/etc/db-credentials")].readOnly'
check_sh 35 "token.txt holds the decoded token" "[ \"\$(tr -d '\n' < '$COURSE/token.txt')\" = \"\$(kubectl -n secret-ns get secret api-token -o jsonpath='{.data.token}' | base64 -d)\" ]"

finish
