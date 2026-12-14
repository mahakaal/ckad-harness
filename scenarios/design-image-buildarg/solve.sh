#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

APP="$COURSE/app"
# 1. a first build fails: COPY references "sever.sh", the file is "server.sh"
ls "$APP"
sed -i 's#^COPY sever\.sh #COPY server.sh #' "$APP/Dockerfile"
# 2. build once with the build argument and both tags
docker build --build-arg VERSION=3.1 \
  -t design-image-buildarg:3.1 -t design-image-buildarg:latest "$APP"
docker image inspect design-image-buildarg:3.1 -f '{{json .Config.Labels}} {{json .Config.Env}}'
# 3. save names exactly the tags to export: only 3.1
docker save design-image-buildarg:3.1 -o "$COURSE/api-3.1.tar"
tar -xOf "$COURSE/api-3.1.tar" manifest.json
