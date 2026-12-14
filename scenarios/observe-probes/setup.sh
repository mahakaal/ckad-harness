#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n probes-ns create deployment frontend --image=nginx:1.27 --replicas=2
wait_deploy probes-ns frontend
