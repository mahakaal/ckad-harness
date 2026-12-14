# CKAD simulator workspace: kubectl, helm, kind, docker CLI, vim/nano, tmux.
# Works on amd64 and arm64 (Apple Silicon) hosts.
FROM ubuntu:24.04

ARG TARGETARCH
ARG KUBECTL_VERSION=v1.35.8
ARG HELM_VERSION=v4.3.0
ARG KIND_VERSION=v0.33.0
ARG DOCKER_VERSION=28.1.1

ENV DEBIAN_FRONTEND=noninteractive \
    KUBECONFIG=/root/.kube/config \
    CKAD_IN_CONTAINER=1 \
    EDITOR=vim \
    LANG=C.UTF-8 \
    LC_ALL=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
      bash bash-completion ca-certificates curl jq less vim nano tmux tzdata \
      gawk procps iputils-ping dnsutils netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

# Arch-specific binaries (TARGETARCH is amd64 or arm64; docker uses x86_64/aarch64).
RUN set -eux; \
    arch="${TARGETARCH:-$(dpkg --print-architecture)}"; \
    darch=$([ "$arch" = arm64 ] && echo aarch64 || echo x86_64); \
    curl -fsSLo /usr/local/bin/kubectl "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/${arch}/kubectl"; \
    curl -fsSLo /usr/local/bin/kind "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-${arch}"; \
    curl -fsSL "https://get.helm.sh/helm-${HELM_VERSION}-linux-${arch}.tar.gz" | tar -xz -C /tmp; \
    mv "/tmp/linux-${arch}/helm" /usr/local/bin/helm; rm -rf "/tmp/linux-${arch}"; \
    curl -fsSL "https://download.docker.com/linux/static/stable/${darch}/docker-${DOCKER_VERSION}.tgz" \
      | tar -xz -C /tmp; \
    mv /tmp/docker/docker /usr/local/bin/docker; rm -rf /tmp/docker; \
    chmod +x /usr/local/bin/kubectl /usr/local/bin/kind /usr/local/bin/helm /usr/local/bin/docker; \
    kubectl version --client; helm version --short; kind version; docker --version

COPY docker/bashrc /etc/ckad/bashrc
COPY docker/vimrc /root/.vimrc
RUN printf '\n[ -f /etc/ckad/bashrc ] && . /etc/ckad/bashrc\n' >> /root/.bashrc \
    && mkdir -p /var/lib/ckad /root/.kube /opt/course

WORKDIR /opt/ckad
COPY . /opt/ckad
# A Windows checkout with core.autocrlf=true has CRLF files: strip the CRs so
# bash, jq and tmux see LF (the Windows launchers sim.cmd/sim.ps1 are left alone).
RUN grep -rlI "$(printf '\r')" /opt/ckad /etc/ckad/bashrc /root/.vimrc \
      | grep -v -e '\.cmd$' -e '\.ps1$' | xargs -r sed -i 's/\r$//' \
    && chmod +x /opt/ckad/ckad /opt/ckad/ui/*.sh /opt/ckad/docker/entrypoint.sh \
    && ln -sf /opt/ckad/ckad /usr/local/bin/ckad

WORKDIR /root
ENTRYPOINT ["/opt/ckad/docker/entrypoint.sh"]
CMD ["workspace"]
