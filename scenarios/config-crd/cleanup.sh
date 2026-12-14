#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/kit.sh"

kubectl delete crd backups.data.ckad.io --ignore-not-found
