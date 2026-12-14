#!/usr/bin/env bash
set -euo pipefail
source "$(dirname "$0")/../../lib/kit.sh"

# 1. add the ENV instruction to the Dockerfile
sed -i '/^FROM/a ENV APP_VERSION=2.0' "$COURSE/app/Dockerfile"
# 2. build and tag
docker build -t ckad-app:2.0 "$COURSE/app"
# 3. export (docker save writes a docker-archive tarball)
docker save ckad-app:2.0 -o "$COURSE/ckad-app-2.0.tar"
# 4. run it once and keep the output
docker run --rm ckad-app:2.0 > "$COURSE/output.txt"
