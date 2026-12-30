ARG BASEFROM=debian:trixie-slim
FROM ${BASEFROM}

LABEL maintainer="Andrea Zuccherelli <andrea@zuccherelli.net>"

ARG CODIUM_VERSION
ARG DEBIAN_FRONTEND=noninteractive

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        gnupg \
        ca-certificates \
        curl \
        jq \
        git \
        openssh-client \
        bash-completion \
        less \
        nano \
        unzip \
        zip \
        ripgrep \
        fd-find \
        fzf \
        locales \
        shfmt \
        shellcheck \
    && if [ -z "${CODIUM_VERSION}" ]; then \
        CODIUM_VERSION="$(curl -fsSL "https://api.github.com/repos/VSCodium/vscodium/releases/latest" \
            | jq -r '.tag_name')"; \
       fi \
    && test -n "${CODIUM_VERSION}" \
    && ARCH="$(dpkg --print-architecture)" \
    && curl -fsSL \
        "https://github.com/VSCodium/vscodium/releases/download/${CODIUM_VERSION}/codium_${CODIUM_VERSION}_${ARCH}.deb" \
        -o /tmp/codium.deb \
    && apt-get install -y --no-install-recommends --no-install-suggests /tmp/codium.deb \
    && sed -i '/en_US.UTF-8/s/^# //g' /etc/locale.gen \
    && locale-gen \
    && apt-get autoremove -y \
    && apt-get autoclean \
    && rm -rf \
        /var/lib/apt/lists/* \
        /var/tmp/* \
        /tmp/*

ENV LANG=en_US.UTF-8 \
    LC_ALL=en_US.UTF-8

COPY --chmod=755 assets/entrypoint.sh /usr/local/bin/entrypoint.sh

RUN useradd -m -s /bin/bash vscodium
USER vscodium
ENV HOME=/home/vscodium
WORKDIR ${HOME}
VOLUME ["${HOME}"]

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
