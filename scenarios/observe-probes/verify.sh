#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

C='.spec.template.spec.containers[?(@.name=="nginx")]'
expect 20 "startupProbe GET / :80, period 2, failures 30" "/ 80 2 30" jp probes-ns deploy/frontend "$C.startupProbe.httpGet.path} {$C.startupProbe.httpGet.port} {$C.startupProbe.periodSeconds} {$C.startupProbe.failureThreshold"
expect 25 "readinessProbe GET / :80, delay 3, period 5" "/ 80 3 5" jp probes-ns deploy/frontend "$C.readinessProbe.httpGet.path} {$C.readinessProbe.httpGet.port} {$C.readinessProbe.initialDelaySeconds} {$C.readinessProbe.periodSeconds"
expect 25 "livenessProbe TCP :80, period 10, failures 3" "80 10 3" jp probes-ns deploy/frontend "$C.livenessProbe.tcpSocket.port} {$C.livenessProbe.periodSeconds} {$C.livenessProbe.failureThreshold"
expect 30 "Both replicas ready with the probes" "/ 2/2/2" jp probes-ns deploy/frontend "$C.readinessProbe.httpGet.path} {.status.updatedReplicas}/{.status.readyReplicas}/{.spec.replicas"

finish
