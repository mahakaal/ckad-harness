#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# The pod hangs in ContainerCreating; the events say:
#   Warning  FailedMount  ... MountVolume.SetUp failed for volume "creds" : secret "reporter-api-credentials" not found
kubectl -n observe-events get events --field-selector type=Warning
echo FailedMount > "$COURSE/reason.txt"
echo reporter-api-credentials > "$COURSE/missing.txt"

# Create the missing Secret; the kubelet retries the mount and the pod starts
kubectl -n observe-events create secret generic reporter-api-credentials --from-literal=api-token=ckad-2026
wait_deploy observe-events reporter 180s
