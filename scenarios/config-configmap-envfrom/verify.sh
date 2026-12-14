#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

NS=config-configmap-envfrom
expect 25 "ConfigMap app-settings has one key per line" "production warn 250" jp $NS cm/app-settings '.data.MODE} {.data.LOG_LEVEL} {.data.MAX_CONNECTIONS'
expect 20 "envpod uses envFrom app-settings with prefix APP_" "APP_ app-settings" jp $NS pod/envpod '.spec.containers[0].envFrom[0].prefix} {.spec.containers[0].envFrom[0].configMapRef.name'
expect 10 "envpod runs busybox:1.36 and is Running" "busybox:1.36 Running" jp $NS pod/envpod '.spec.containers[0].image} {.status.phase'
expect 15 "APP_MODE=production inside the container" production kubectl -n $NS exec envpod -- printenv APP_MODE
expect 15 "APP_LOG_LEVEL=warn inside the container" warn kubectl -n $NS exec envpod -- printenv APP_LOG_LEVEL
expect 15 "APP_MAX_CONNECTIONS=250 inside the container" 250 kubectl -n $NS exec envpod -- printenv APP_MAX_CONNECTIONS

finish
