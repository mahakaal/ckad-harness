#!/usr/bin/env bash
source "$(dirname "$0")/../../lib/grade.sh"
begin

check_sh 20 "Dockerfile sets ENV APP_VERSION=2.0" "grep -Eq '^ENV[[:space:]]+APP_VERSION(=|[[:space:]]+)\"?2\.0\"?' '$COURSE/app/Dockerfile'"
check_sh 25 "Image ckad-app:2.0 exists with APP_VERSION=2.0" "docker image inspect ckad-app:2.0 -f '{{json .Config.Env}}' | grep -q 'APP_VERSION=2.0'"
check_sh 30 "Tarball contains ckad-app:2.0" "tar -xOf '$COURSE/ckad-app-2.0.tar' manifest.json | jq -e '[.[].RepoTags[]?] | index(\"ckad-app:2.0\") != null'"
check_sh 25 "output.txt holds the container output" "grep -q 'ckad-app version 2.0' '$COURSE/output.txt'"

finish
