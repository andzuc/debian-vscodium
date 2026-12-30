#!/bin/bash
MYDIR="$(cd "$(dirname "$0")" && pwd)"
set -euo pipefail

VOLUME_NAME="vscodium_config"
IMAGE_NAME="andzuc/vscodium:latest"
INIT_SCRIPT_SRC="${MYDIR}/../context/assets/.init.sh"

if [ ! -f "$INIT_SCRIPT_SRC" ]; then
    echo "Errore: file non trovato: $INIT_SCRIPT_SRC" >&2
    exit 1
fi

echo ">>> Creazione (se non esiste) del volume '${VOLUME_NAME}'..."
docker volume create "$VOLUME_NAME" > /dev/null

echo ">>> Configurazione di .init.sh e .gnupg nel volume '${VOLUME_NAME}'..."
docker run --rm -u root \
    --entrypoint bash \
    --mount "type=volume,source=${VOLUME_NAME},target=/home/vscodium" \
    --mount "type=bind,source=${INIT_SCRIPT_SRC},target=/tmp/.init.sh,readonly" \
    "$IMAGE_NAME" \
    -euo pipefail -c '
        cp /tmp/.init.sh /home/vscodium/.init.sh
        chown vscodium:vscodium /home/vscodium/.init.sh
        chmod 755 /home/vscodium/.init.sh

        mkdir -p /home/vscodium/.gnupg
        chown -R vscodium:vscodium /home/vscodium/.gnupg
        chmod 700 /home/vscodium/.gnupg
    '

echo ">>> Setup completato con successo."