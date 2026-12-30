#!/bin/bash
set -euo pipefail

INIT_MARKER="${HOME}/.vscodium_init_done"
CUSTOM_HOOK="${HOME}/.init.sh"

# Esegui l'inizializzazione solo se il volume è nuovo (o manca il marker)
if [ ! -f "$INIT_MARKER" ]; then
    echo ">>> Prima inizializzazione di ${HOME}..."

    # Qui puoi mettere comandi di inizializzazione di default, ad es.:
    # - creare directory base
    # - configurare alias/bashrc
    # - installare estensioni VSCodium di default (codium --install-extension ...)

    touch "$INIT_MARKER"
fi

# Opzionale: se l'utente ha uno script personalizzato nel volume, eseguilo
if [ -x "$CUSTOM_HOOK" ]; then
    echo ">>> Esecuzione hook personalizzato: $CUSTOM_HOOK"
    "$CUSTOM_HOOK"
fi

# Avvia VSCodium passando eventuali argomenti del docker run
exec /usr/bin/codium --wait --no-sandbox --verbose "$@"
