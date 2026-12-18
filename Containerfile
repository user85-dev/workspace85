FROM docker.io/library/debian:trixie-slim

ARG U=u85 UID=1000 GID=1000
ARG LAZYDOCKER_VERSION=0.25.2
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 SHELL=/usr/bin/zsh \
    XDG_RUNTIME_DIR=/run/user/${UID} \
    DOCKER_HOST=unix:///run/user/${UID}/podman/podman.sock
LABEL devcontainer.metadata='[{"overrideCommand":false}]'

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates crun curl fuse-overlayfs git podman podman-compose uidmap zsh \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd -g ${GID} ${U} \
    && useradd -m -u ${UID} -g ${GID} -s /usr/bin/zsh ${U} \
    && printf '%s:1:999\n%s:1001:64536\n' "${U}" "${U}" | tee /etc/subuid /etc/subgid >/dev/null \
    && ln -s /usr/bin/podman /usr/local/bin/docker

RUN install -d -o ${UID} -g ${GID} -m 700 /run/user/${UID}

RUN case "$(uname -m)" in \
        x86_64) arch=x86_64; sha=0d9dbfc26068b218e7ed84b104748cadc6e3cf733c0afd35465306fb39b9523c ;; \
        aarch64) arch=arm64; sha=005c38b685aaa557e7d646d83a3dadb5024340eeed8c6a2e1949eee6f530de23 ;; \
        *) echo "unsupported arch: $(uname -m)" >&2; exit 1 ;; \
    esac \
    && curl -fsSL -o /tmp/lazydocker.tar.gz \
        "https://github.com/jesseduffield/lazydocker/releases/download/v${LAZYDOCKER_VERSION}/lazydocker_${LAZYDOCKER_VERSION}_Linux_${arch}.tar.gz" \
    && echo "${sha}  /tmp/lazydocker.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/lazydocker.tar.gz -C /usr/local/bin lazydocker \
    && rm /tmp/lazydocker.tar.gz

COPY --chown=${UID}:${GID} config/containers.conf config/storage.conf /home/${U}/.config/containers/
COPY config/shortnames.conf /etc/containers/registries.conf.d/shortnames.conf
COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh
USER ${U}
WORKDIR /home/${U}
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["sleep", "infinity"]
