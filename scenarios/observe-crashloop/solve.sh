#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

NS=observe-crashloop
kubectl -n $NS get pods
# The log says: "httpd: invalid option -- 'H'" and the usage lists "-h HOME"
pod=$(kubectl -n $NS get pods -l app=status-page -o jsonpath='{.items[0].metadata.name}')
kubectl -n $NS logs "$pod" --previous 2>/dev/null | head -n 3 || kubectl -n $NS logs "$pod" | head -n 3

# Fix the flag (-H -> -h); kubectl edit works as well
kubectl -n $NS patch deployment status-page --type=json -p '[
  {"op": "replace", "path": "/spec/template/spec/containers/0/command",
   "value": ["sh", "-c", "mkdir -p /var/www && echo '\''status: all systems operational'\'' > /var/www/index.html && exec httpd -f -p 8080 -h /var/www"]}
]'
wait_deploy $NS status-page 180s
kubectl -n $NS get pods
