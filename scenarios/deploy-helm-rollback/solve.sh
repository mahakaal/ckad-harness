#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"
NS=deploy-helm-rollback

# Revision 3 introduced the broken tag; revision 2 ran nginx:1.26 fine
helm -n $NS history billing
helm -n $NS get values billing --revision 2
kubectl -n $NS get pods

# Roll back: Helm creates revision 4 with the config of revision 2
helm -n $NS rollback billing 2 --wait --timeout 120s
wait_deploy $NS billing 180s
echo 2 > "$COURSE/revision.txt"
helm -n $NS history billing
