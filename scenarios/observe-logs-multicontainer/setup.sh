#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# Every container prints a fixed log once, then idles. proxy has 7 WARN lines,
# auth 3 and audit 5, so counting over the whole pod gives a wrong answer.
kubectl -n observe-logs-multicontainer apply -f - <<'YAML'
apiVersion: v1
kind: Pod
metadata:
  name: gateway
  labels: {app: gateway}
spec:
  containers:
  - name: proxy
    image: busybox:1.36
    command: ["sh", "-c"]
    args:
    - |
      for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22 23 24; do
        case $((i % 7)) in
          0|3) echo "WARN  proxy upstream slow route=/api/orders req=$i latency=$((i * 37))ms" ;;
          5)   echo "ERROR proxy upstream reset route=/api/cart req=$i" ;;
          *)   echo "INFO  proxy GET /api/items req=$i status=200" ;;
        esac
      done
      echo "INFO  proxy warmup done (no WARNings expected)"
      exec sleep 86400
  - name: auth
    image: busybox:1.36
    command: ["sh", "-c"]
    args:
    - |
      for u in alice bob carol dave erin frank grace; do
        echo "INFO  auth login ok user=$u"
      done
      echo "WARN  auth token near expiry user=bob"
      echo "WARN  auth password retry user=mallory attempt=3"
      echo "ERROR auth login denied user=mallory reason=locked"
      echo "WARN  auth clock skew 2s"
      echo "INFO  auth sessions=7"
      exec sleep 86400
  - name: audit
    image: busybox:1.36
    command: ["sh", "-c"]
    args:
    - |
      for i in 1 2 3 4 5; do
        echo "WARN  audit buffer at $((i * 15))% req=$i"
        echo "INFO  audit flushed batch=$i"
      done
      exec sleep 86400
YAML
wait_pods observe-logs-multicontainer app=gateway
