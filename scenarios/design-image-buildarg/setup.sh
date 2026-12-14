#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

docker rmi -f design-image-buildarg:3.1 design-image-buildarg:latest >/dev/null 2>&1 || true
mkdir -p "$COURSE/app"
# The COPY line references a file that does not exist (server.sh is the real one).
cat > "$COURSE/app/Dockerfile" <<'DOCKERFILE'
FROM alpine:3.20
ARG VERSION=dev
LABEL org.opencontainers.image.version=$VERSION
ENV APP_VERSION=$VERSION
WORKDIR /srv
COPY sever.sh /srv/server.sh
CMD ["sh", "/srv/server.sh"]
DOCKERFILE
cat > "$COURSE/app/server.sh" <<'SCRIPT'
echo "ckad-api version ${APP_VERSION:-unknown} ready"
SCRIPT
