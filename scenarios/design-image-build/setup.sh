#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

mkdir -p "$COURSE/app"
cat > "$COURSE/app/Dockerfile" <<'EOF'
FROM alpine:3.20
COPY run.sh /run.sh
CMD ["sh", "/run.sh"]
EOF
cat > "$COURSE/app/run.sh" <<'EOF'
echo "ckad-app version ${APP_VERSION:-unknown}"
EOF
docker rmi -f ckad-app:2.0 >/dev/null 2>&1 || true
