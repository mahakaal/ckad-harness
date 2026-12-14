#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

kubectl delete ingressclass network-ingress-fix-class --ignore-not-found >/dev/null
