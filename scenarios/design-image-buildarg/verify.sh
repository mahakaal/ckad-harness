#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

IMG=design-image-buildarg
TAR="$COURSE/api-3.1.tar"
check_sh 10 "Dockerfile copies server.sh (ARG/LABEL/ENV kept)" "D='$COURSE/app/Dockerfile'; grep -Eq '^COPY[[:space:]]+server\.sh[[:space:]]' \"\$D\" && grep -Eq '^ARG[[:space:]]+VERSION' \"\$D\" && grep -q '^LABEL' \"\$D\" && grep -q '^ENV' \"\$D\""
expect 20 "Image $IMG:3.1 has label version 3.1" 3.1 docker image inspect "$IMG:3.1" -f '{{index .Config.Labels "org.opencontainers.image.version"}}'
check_sh 15 "Image $IMG:3.1 has ENV APP_VERSION=3.1" "docker image inspect $IMG:3.1 -f '{{json .Config.Env}}' | grep -q '\"APP_VERSION=3.1\"'"
check_sh 15 "$IMG:latest is the same image as $IMG:3.1" "a=\$(docker image inspect $IMG:3.1 -f '{{.Id}}') && b=\$(docker image inspect $IMG:latest -f '{{.Id}}') && [ -n \"\$a\" ] && [ \"\$a\" = \"\$b\" ]"
check_sh 25 "api-3.1.tar contains $IMG:3.1" "tar -xOf '$TAR' manifest.json | jq -e '[.[].RepoTags[]?] | index(\"$IMG:3.1\") != null'"
check_sh 15 "api-3.1.tar does not contain the latest tag" "tar -xOf '$TAR' manifest.json | jq -e '[.[].RepoTags[]?] | (index(\"$IMG:3.1\") != null) and (index(\"$IMG:latest\") == null)'"

finish
