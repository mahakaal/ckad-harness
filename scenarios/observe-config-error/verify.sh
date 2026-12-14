#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 25 "ConfigMap notifier-config has SMTP_HOST" smtp.example.com jp cfgerr-ns cm/notifier-config .data.SMTP_HOST
expect 25 "ConfigMap notifier-config has SMTP_PORT" 587 jp cfgerr-ns cm/notifier-config .data.SMTP_PORT
expect 10 "Deployment still reads the ConfigMap" "notifier-config notifier-config" jp cfgerr-ns deploy/notifier '.spec.template.spec.containers[0].env[*].valueFrom.configMapKeyRef.name'
expect 20 "Deployment is available" 1 jp cfgerr-ns deploy/notifier .status.availableReplicas
expect 20 "Container sees the values" "smtp.example.com:587" kubectl -n cfgerr-ns exec deploy/notifier -- sh -c 'echo $SMTP_HOST:$SMTP_PORT'

finish
