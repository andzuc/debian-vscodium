ARG BASEFROM=debian:trixie-slim
FROM ${BASEFROM}

LABEL maintainer="Andrea Zuccherelli <andrea@zuccherelli.net>"

ARG CODIUM_VERSION
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        ca-certificates \
        curl \
        jq \
    && if [ -z "${CODIUM_VERSION}" ]; then \
        CODIUM_VERSION="$(curl -fsSL "https://api.github.com/repos/VSCodium/vscodium/releases/latest" \
            | jq -r '.tag_name')"; \
       fi \
    && test -n "${CODIUM_VERSION}" \
    && curl -fsSL \
        "https://github.com/VSCodium/vscodium/releases/download/${CODIUM_VERSION}/codium_${CODIUM_VERSION}_amd64.deb" \
        -o /tmp/codium.deb \
    && apt-get install -y --no-install-recommends --no-install-suggests /tmp/codium.deb \
    && apt-get purge -y curl jq \
    && apt-get autoremove -y \
    && apt-get autoclean \
    && rm -rf \
        /var/lib/apt/lists/* \
        /var/tmp/* \
        /tmp/*

RUN useradd -m -s /bin/bash vscodium
USER vscodium
ENV HOME=/home/vscodium
WORKDIR ${HOME}
VOLUME ["${HOME}"]

ENTRYPOINT ["/usr/bin/codium", "--wait", "--no-sandbox", "--verbose"]
