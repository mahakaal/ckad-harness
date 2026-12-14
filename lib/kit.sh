#!/usr/bin/env bash
# lib/kit.sh - helpers for scenario scripts (setup.sh, solve.sh, verify.sh,
# cleanup.sh). Every scenario script starts with:
#
#   source "$(dirname "$0")/../../lib/kit.sh"
#
# so it also works when run by hand. Provides TASK_ID, COURSE (the task's
# /opt/course/<id> folder), node names and wait/probe helpers.

KIT_SCENARIO_DIR="$(cd "$(dirname "$0")" && pwd)"
CKAD_HOME="${CKAD_HOME:-$(cd "$KIT_SCENARIO_DIR/../.." && pwd)}"
TASK_ID="${TASK_ID:-$(basename "$KIT_SCENARIO_DIR")}"
CKAD_CLUSTER="${CKAD_CLUSTER:-ckad-sim}"
CKAD_COURSE_DIR="${CKAD_COURSE_DIR:-/opt/course}"
COURSE="${COURSE:-$CKAD_COURSE_DIR/$TASK_ID}"
NODE_CP="${CKAD_CLUSTER}-control-plane"
NODE_WORKER="${CKAD_CLUSTER}-worker"
PROBE_IMAGE="${PROBE_IMAGE:-busybox:1.36}"
export TASK_ID COURSE CKAD_HOME CKAD_CLUSTER

# wait_deploy <ns> <name> [timeout] - wait for a Deployment rollout.
wait_deploy() {
  kubectl -n "$1" rollout status "deployment/$2" --timeout="${3:-120s}" >/dev/null
}

# wait_pods <ns> <selector> [timeout] - wait until matching pods are Ready.
wait_pods() {
  local ns="$1" sel="$2" timeout="${3:-120s}" i
  # `kubectl wait` fails immediately when no pod exists yet.
  for i in $(seq 1 30); do
    [ -n "$(kubectl -n "$ns" get pods -l "$sel" -o name 2>/dev/null)" ] && break
    sleep 1
  done
  kubectl -n "$ns" wait --for=condition=Ready pod -l "$sel" --timeout="$timeout" >/dev/null
}

# wait_gone <ns> <kind/name> - wait until an object disappears.
wait_gone() {
  kubectl -n "$1" wait --for=delete "$2" --timeout="${3:-60s}" >/dev/null 2>&1 || true
}

# in_pod <ns> <labels|-> <cmd...> - run a command in a throwaway busybox pod
# inside <ns>, optionally labelled (for NetworkPolicy checks). Returns the
# command's exit code, or 99 when the probe pod itself could not run.
in_pod() {
  local ns="$1" labels="$2" name rc; shift 2
  name="ckad-probe-$RANDOM$RANDOM"
  local args=(-n "$ns" run "$name" --image="$PROBE_IMAGE" --restart=Never --image-pull-policy=IfNotPresent)
  [ "$labels" != "-" ] && [ -n "$labels" ] && args+=(--labels="$labels")
  kubectl "${args[@]}" --command -- sleep 120 >/dev/null 2>&1 || return 99
  if kubectl -n "$ns" wait --for=condition=Ready "pod/$name" --timeout=60s >/dev/null 2>&1; then
    kubectl -n "$ns" exec "$name" -- "$@" 2>/dev/null
    rc=$?
  else
    rc=99
  fi
  kubectl -n "$ns" delete pod "$name" --grace-period=0 --force --wait=false >/dev/null 2>&1
  return "$rc"
}

# probe <ns> <url> [labels] - HTTP GET from a throwaway pod; prints the body.
# Retries briefly: a Service created a moment ago may not be routable yet.
probe() {
  in_pod "$1" "${3:--}" sh -c 'for i in 1 2 3; do wget -qO- -T 3 "$0" && exit 0; sleep 2; done; exit 1' "$2"
}

# probe_tcp <ns> <host> <port> [labels] - TCP connect test from a throwaway pod.
probe_tcp() { in_pod "$1" "${4:--}" nc -z -w 3 "$2" "$3"; }

# probe_blocked <ns> <host> <port> [labels] - succeeds only when the probe pod
# ran and the connection really failed (a probe that could not start is not
# evidence that a NetworkPolicy blocks traffic).
probe_blocked() {
  local rc
  in_pod "$1" "${4:--}" nc -z -w 3 "$2" "$3"; rc=$?
  [ "$rc" -ne 0 ] && [ "$rc" -ne 99 ]
}

# node_exec <node> <cmd...> - run a command inside a kind node container.
node_exec() {
  local node="$1"; shift
  docker exec "$node" "$@"
}

# check_sh snippets run in a child bash: make the helpers available there too.
export PROBE_IMAGE NODE_CP NODE_WORKER
export -f wait_deploy wait_pods wait_gone in_pod probe probe_tcp probe_blocked node_exec
