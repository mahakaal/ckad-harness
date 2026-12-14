#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/kit.sh"

kubectl delete crd widgets.config-crd-discover.ckad.io gadgets.config-crd-discover.ckad.io \
  gizmos.config-crd-discover.ckad.io sprockets.config-crd-discover-other.ckad.io --ignore-not-found
