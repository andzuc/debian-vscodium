#!/bin/bash
EXTENSIONS=(
    "foxundermoon.shell-format"
)

INSTALLED_EXTENSIONS="$(codium --list-extensions 2>/dev/null || true)"

for ext in "${EXTENSIONS[@]}"; do
    if ! grep -Fxqi "$ext" <<< "$INSTALLED_EXTENSIONS"; then
        echo ">>> Installazione estensione: $ext"
        codium --install-extension "$ext" --force
    else
        echo ">>> Estensione già installata: $ext"
    fi
done

SETTINGS_DIR="$HOME/.config/VSCodium/User"
SETTINGS_FILE="$SETTINGS_DIR/settings.json"

mkdir -p "$SETTINGS_DIR"

if [ ! -f "$SETTINGS_FILE" ]; then
    echo ">>> Creazione di settings.json predefinito..."
    cat <<'EOF' > "$SETTINGS_FILE"
{
    "workbench.colorTheme": "Visual Studio Light",
    "[shellscript]": {
        "editor.defaultFormatter": "foxundermoon.shell-format",
        "shellformat.path": "/usr/bin/shfmt"
    }
}
EOF
fi