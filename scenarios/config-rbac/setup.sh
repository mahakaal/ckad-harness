#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl -n rbac-ns create deployment bot --image=busybox:1.36 -- sleep 3600
