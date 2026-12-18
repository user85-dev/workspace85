FROM docker.io/library/debian:trixie-slim

ARG U=u85 UID=1000 GID=1000
ARG BUN_VERSION=1.3.6
ARG NODE_VERSION=22.24.0
ENV DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 SHELL=/usr/bin/zsh
LABEL devcontainer.metadata='[{"overrideCommand":false}]'

RUN apt-get update && apt-get install -y --no-install-recommends \
        ca-certificates curl git unzip zsh \
    && rm -rf /var/lib/apt/lists/* \
    && groupadd -g ${GID} ${U} \
    && useradd -m -u ${UID} -g ${GID} -s /usr/bin/zsh ${U}

RUN case "$(uname -m)" in \
        x86_64) bunarch=x64; bunsha=9ba98d2134550d6690875b23a4f5c48e74b7cb267e8cc1b8f52605921c6c11ef; nodearch=x64; nodesha=041b90ba23e6cdf953295aa9eb437e4eba1e161eb492d52b63c1860ae428a463 ;; \
        aarch64) bunarch=aarch64; bunsha=5afd12b366ba2d8297245cc29c039416334dd872152c1db02e5c8aa8c66e96b1; nodearch=arm64; nodesha=c43161714546e5d65752727747aa2cec49248b03429bc26d406a8c1b097cee85 ;; \
        *) echo "unsupported arch: $(uname -m)" >&2; exit 1 ;; \
    esac \
    && curl -fsSL -o /tmp/bun.zip \
        "https://github.com/oven-sh/bun/releases/download/bun-v${BUN_VERSION}/bun-linux-${bunarch}.zip" \
    && echo "${bunsha}  /tmp/bun.zip" | sha256sum -c - \
    && unzip -q /tmp/bun.zip -d /tmp/bun-unzip \
    && install -m 0755 "/tmp/bun-unzip/bun-linux-${bunarch}/bun" /usr/local/bin/bun \
    && ln -s /usr/local/bin/bun /usr/local/bin/bunx \
    && rm -rf /tmp/bun.zip /tmp/bun-unzip \
    && curl -fsSL -o /tmp/node.tar.gz \
        "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-${nodearch}.tar.gz" \
    && echo "${nodesha}  /tmp/node.tar.gz" | sha256sum -c - \
    && tar -xzf /tmp/node.tar.gz -C /usr/local --strip-components=1 \
    && rm /tmp/node.tar.gz

COPY --chmod=0755 entrypoint.sh /usr/local/bin/entrypoint.sh
USER ${U}
WORKDIR /home/${U}
ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
CMD ["sleep", "infinity"]
