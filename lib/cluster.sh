#!/usr/bin/env bash
# lib/cluster.sh - kind cluster lifecycle: up, status, down, image preload,
# add-ons (metrics-server) and the doctor.
#
# kind drives the Docker daemon behind /var/run/docker.sock. Inside the
# simulator container that daemon belongs to the host, so the API server's
# 127.0.0.1 port is the host's: the container joins the "kind" network and the
# kubeconfig is pointed at the control plane's address on that network.

CKAD_NODE_IMAGE="kindest/node:${CKAD_K8S_VERSION}"
CKAD_IMAGES=(nginx:1.25 nginx:1.26 nginx:1.27 nginx:alpine busybox:1.36 alpine:3.20 redis:7-alpine
)

cluster_exists() { kind get clusters 2>/dev/null | grep -qx "$CKAD_CLUSTER"; }

cluster_reachable() {
  kubectl --context "$CKAD_CONTEXT" get --raw=/readyz --request-timeout=5s >/dev/null 2>&1
}

cluster_nodes() { docker ps -a --filter "label=io.x-k8s.kind.cluster=$CKAD_CLUSTER" --format '{{.Names}}'; }

# Docker Desktop restarts leave kind node containers stopped; start them.
_start_stopped_nodes() {
  local node
  for node in $(cluster_nodes); do
    if [ "$(docker inspect -f '{{.State.Running}}' "$node")" != true ]; then
      info "Starting stopped node $node"
      docker start "$node" >/dev/null
    fi
  done
}

# _node_image - the plain kind node image, or (CKAD_KMSG_FIX=1) a variant with
# a /dev/kmsg fix for docker-in-docker hosts where the kubelet cannot open it.
# Docker Desktop does not need it.
_node_image() {
  if [ "${CKAD_KMSG_FIX:-0}" != 1 ]; then printf '%s' "$CKAD_NODE_IMAGE"; return; fi
  local fixed="${CKAD_NODE_IMAGE}-kmsg-fixed"
  if ! docker image inspect "$fixed" >/dev/null 2>&1; then
    printf 'FROM %s\nRUN printf "[Service]\\nExecStartPre=/bin/sh -c \\"[ -e /dev/kmsg ] || ln -sf /dev/console /dev/kmsg\\"\\n" > /etc/systemd/system/kubelet.service.d/11-kmsg-fix.conf\n' \
      "$CKAD_NODE_IMAGE" | docker build -q -t "$fixed" - >/dev/null
  fi
  printf '%s' "$fixed"
}

_write_kubeconfig() {
  local kc="${KUBECONFIG:-$HOME/.kube/config}" tmp ip
  mkdir -p "$(dirname "$kc")"
  tmp=$(mktemp)
  # Export to a temp file first so a failure never truncates the real config.
  kind export kubeconfig --name "$CKAD_CLUSTER" --kubeconfig "$tmp" >/dev/null 2>&1 || { rm -f "$tmp"; return 1; }
  if in_container; then
    local me; me=$(hostname)
    if ! docker inspect -f '{{range $k, $v := .NetworkSettings.Networks}}{{println $k}}{{end}}' "$me" 2>/dev/null | grep -qx kind; then
      docker network connect kind "$me" >/dev/null 2>&1 || true
    fi
    ip=$(docker inspect -f '{{with index .NetworkSettings.Networks "kind"}}{{.IPAddress}}{{end}}' "${CKAD_CLUSTER}-control-plane")
    [ -n "$ip" ] && kubectl --kubeconfig "$tmp" config set-cluster "$CKAD_CONTEXT" --server="https://$ip:6443" >/dev/null
  fi
  # Merge: keep other contexts the user may have, make ours current.
  if [ -s "$kc" ]; then
    KUBECONFIG="$tmp:$kc" kubectl config view --flatten > "$tmp.merged" && mv -f "$tmp.merged" "$kc"
  else
    mv -f "$tmp" "$kc"
  fi
  rm -f "$tmp"
  chmod 600 "$kc"
  kubectl config use-context "$CKAD_CONTEXT" >/dev/null
  kubectl config set-context --current --namespace=default >/dev/null
}

cluster_up() {
  local images=auto addons=true
  for a in "$@"; do
    case "$a" in --images) images=always ;; --no-images) images=never ;; --no-addons) addons=false ;; esac
  done
  local created=false
  if cluster_exists; then
    _start_stopped_nodes
  else
    info "Creating kind cluster '$CKAD_CLUSTER' (Kubernetes $CKAD_K8S_VERSION). This takes a minute..."
    kind create cluster --name "$CKAD_CLUSTER" --image "$(_node_image)" \
      --config "$CKAD_HOME/config/kind.yaml" --wait 120s || die "kind create cluster failed."
    created=true
  fi
  _write_kubeconfig || die "Could not export the kubeconfig for '$CKAD_CLUSTER'."
  local i
  for i in $(seq 1 60); do cluster_reachable && break; sleep 2; done
  cluster_reachable || die "API server is not answering. Try: ckad cluster down && ckad cluster up"

  if [ "$images" = always ] || { [ "$images" = auto ] && [ "$created" = true ]; }; then cluster_images; fi
  if [ "$addons" = true ] && [ "$created" = true ]; then cluster_addons; fi
  _ensure_system_namespace
  ok "Cluster '$CKAD_CLUSTER' is ready (context $CKAD_CONTEXT)."
}

_ensure_system_namespace() {
  kubectl create namespace ckad-system --dry-run=client -o yaml | kubectl apply -f - >/dev/null 2>&1 || true
}

# cluster_images - preload images so scenarios start fast and work offline.
cluster_images() {
  local img node nodes
  nodes=$(cluster_nodes)
  info "Preloading images into the nodes..."
  for img in "${CKAD_IMAGES[@]}"; do
    if ! docker image inspect "$img" >/dev/null 2>&1; then
      docker pull -q "$img" >/dev/null 2>&1 || { warn "  pull failed: $img (nodes will pull it on demand)"; continue; }
    fi
    for node in $nodes; do
      if docker exec "$node" crictl inspecti "$img" >/dev/null 2>&1 \
         || docker exec "$node" crictl inspecti "docker.io/$img" >/dev/null 2>&1 \
         || docker exec "$node" crictl inspecti "docker.io/library/$img" >/dev/null 2>&1; then
        continue
      fi
      docker save "$img" | docker exec -i "$node" ctr -n k8s.io images import --digests - >/dev/null 2>&1 \
        || warn "  load failed: $img -> $node"
    done
    printf '  %s✔%s %s\n' "$C_GREEN" "$C_RESET" "$img"
  done
}

# cluster_addons - metrics-server (for `kubectl top`). Best effort: needs network.
cluster_addons() {
  info "Installing metrics-server (kubectl top)..."
  if kubectl apply -f "https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml" >/dev/null 2>&1; then
    kubectl -n kube-system patch deployment metrics-server --type=json \
      -p '[{"op":"add","path":"/spec/template/spec/containers/0/args/-","value":"--kubelet-insecure-tls"}]' >/dev/null 2>&1 || true
    ok "metrics-server installed (it needs ~1 minute before 'kubectl top' works)."
  else
    warn "metrics-server could not be installed (offline?). 'kubectl top' will not work."
  fi
}

cluster_down() {
  cluster_exists || { info "Cluster '$CKAD_CLUSTER' does not exist."; return 0; }
  confirm "Delete the kind cluster '$CKAD_CLUSTER'?" || [ "${1:-}" = --yes ] || return 0
  kind delete cluster --name "$CKAD_CLUSTER"
  rm -f "$EXAM_FILE" "$PRACTICE_FILE"
}

cluster_status() {
  if ! cluster_exists; then warn "Cluster '$CKAD_CLUSTER' does not exist. Run: ckad cluster up"; return 1; fi
  if cluster_reachable; then
    ok "Cluster '$CKAD_CLUSTER' is reachable (context $CKAD_CONTEXT)."
    kubectl get nodes -o wide 2>/dev/null | cut -c1-110
  else
    warn "Cluster exists but the API server is not reachable. Run: ckad cluster up"
    return 1
  fi
}

# doctor - check everything the simulator depends on, with a fix for each.
doctor() {
  local fails=0
  _d() { # _d <ok?> <label> <fix>
    if [ "$1" = 0 ]; then printf '  %s✔%s %s\n' "$C_GREEN" "$C_RESET" "$2"
    else printf '  %s✘%s %s  %s→ %s%s\n' "$C_RED" "$C_RESET" "$2" "$C_GREY" "$3" "$C_RESET"; fails=$((fails + 1)); fi
  }
  printf '%sckad doctor%s\n' "$C_BOLD" "$C_RESET"
  local t
  for t in kubectl kind docker helm jq tmux; do
    command -v "$t" >/dev/null 2>&1; _d $? "$t installed" "install $t (the container image has it)"
  done
  docker info >/dev/null 2>&1; _d $? "Docker daemon reachable" "start Docker Desktop / mount /var/run/docker.sock"
  cluster_exists; _d $? "kind cluster '$CKAD_CLUSTER' exists" "ckad cluster up"
  cluster_reachable; _d $? "API server reachable" "ckad cluster up"
  if cluster_reachable; then
    [ "$(kubectl get nodes --no-headers 2>/dev/null | grep -c ' Ready')" -ge 1 ]; _d $? "nodes Ready" "kubectl get nodes; ckad cluster up"
    kubectl -n kube-system get deploy metrics-server >/dev/null 2>&1; _d $? "metrics-server installed (optional)" "ckad cluster addons"
    kubectl get storageclass standard >/dev/null 2>&1; _d $? "default StorageClass 'standard'" "recreate the cluster"
  fi
  mkdir -p "$CKAD_COURSE_DIR" 2>/dev/null && [ -w "$CKAD_COURSE_DIR" ]; _d $? "course folder $CKAD_COURSE_DIR writable" "sudo mkdir -p $CKAD_COURSE_DIR && sudo chown \$USER $CKAD_COURSE_DIR"
  echo
  if [ "$fails" -eq 0 ]; then ok "All good."; else warn "$fails problem(s) found."; fi
  return "$fails"
}
