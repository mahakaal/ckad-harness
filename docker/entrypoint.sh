#!/usr/bin/env bash
# docker/entrypoint.sh - bring the cluster up, then open the workspace.
#   (default)        cluster up + tmux workspace
#   shell            cluster up + plain bash
#   <anything else>  run it as-is (e.g. `ckad validate --all`)
# Not `set -e`: a failed cluster start still lands in a usable shell.
set -uo pipefail

mode="${1:-workspace}"

up() {
  if ! ckad cluster up; then
    echo
    echo "The cluster did not start. You are in a shell: run 'ckad doctor', then 'ckad cluster up'." >&2
  fi
}

case "$mode" in
  workspace) up; exec /opt/ckad/ui/workspace.sh ;;
  shell)     up; exec bash -l -i ;;
  *)         ckad cluster up >/dev/null 2>&1 || true; exec "$@" ;;
esac
