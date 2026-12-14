#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

expect 15 "Namespace still enforces restricted" restricted jp - ns/psa-ns '.metadata.labels.pod-security\.kubernetes\.io/enforce'
check_sh 20 "pod.yaml passes the restricted profile (server dry-run)" "out=\$(kubectl apply --dry-run=server -f '$COURSE/pod.yaml' 2>&1) && ! grep -qi forbidden <<<\"\$out\""
expect 15 "Pod secure-app uses busybox:1.36" busybox:1.36 jp psa-ns pod/secure-app '.spec.containers[0].image'
expect 30 "Pod secure-app is running" Running jp psa-ns pod/secure-app .status.phase
expect_match 20 "Container does not run as root" '^[1-9][0-9]*$' kubectl -n psa-ns exec secure-app -- id -u

finish
