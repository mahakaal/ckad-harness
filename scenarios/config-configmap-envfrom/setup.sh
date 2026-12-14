#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

mkdir -p "$COURSE"
cat > "$COURSE/app.env" <<'ENV'
# application settings
MODE=production
LOG_LEVEL=warn
MAX_CONNECTIONS=250
ENV
