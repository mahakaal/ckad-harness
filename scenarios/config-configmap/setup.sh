#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

cat > "$COURSE/app.properties" <<'EOF'
server.port=8080
cache.size=256
EOF
