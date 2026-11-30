#!/usr/bin/env sh
# Install Caelestia Desktop Clock into $XDG_CONFIG_HOME/quickshell/desktop-clock.
# - Never overwrites an existing user config.json.
# - Inserts Hyprland blur & autostart integration block if hyprland.conf exists and lacks it.
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET_DIR="$CONFIG_HOME/quickshell/desktop-clock"
HYPR_CONF="$CONFIG_HOME/hypr/hyprland.conf"

MARKER_BEGIN="# >>> caelestia-desktop-clock >>>"
MARKER_END="# <<< caelestia-desktop-clock <<<"

if ! command -v qs >/dev/null 2>&1; then
    echo "Error: Quickshell (qs) is required but not found in PATH." >&2
    exit 1
fi

mkdir -p "$TARGET_DIR"

if [ "$REPO_ROOT" = "$TARGET_DIR" ]; then
    echo "Installing in-place at $TARGET_DIR"
else
    echo "Installing Caelestia Desktop Clock to $TARGET_DIR ..."
    for item in shell.qml settings.qml src config scripts integrations docs assets AGENTS.md README.md CHANGELOG.md CONTRIBUTING.md; do
        if [ -e "$REPO_ROOT/$item" ]; then
            rm -rf "$TARGET_DIR/$item"
            cp -a "$REPO_ROOT/$item" "$TARGET_DIR/$item"
        fi
    done
fi

if [ ! -f "$TARGET_DIR/config.json" ]; then
    cp "$TARGET_DIR/config/default.json" "$TARGET_DIR/config.json"
    echo "Created default configuration at $TARGET_DIR/config.json"
else
    echo "Preserved existing configuration at $TARGET_DIR/config.json"
fi

# Hyprland integration (safe, idempotent)
if [ -f "$HYPR_CONF" ]; then
    if grep -qF "$MARKER_BEGIN" "$HYPR_CONF" || grep -q "desktop-clock" "$HYPR_CONF"; then
        echo "Hyprland integration already present in $HYPR_CONF (left untouched)"
    else
        printf '\n%s\nsource = %s/integrations/hyprland/desktop-clock.conf\n%s\n' \
            "$MARKER_BEGIN" "$TARGET_DIR" "$MARKER_END" >> "$HYPR_CONF"
        echo "Added Hyprland blur & autostart integration to $HYPR_CONF"
    fi
else
    echo "No $HYPR_CONF found; skipping Hyprland auto-integration."
    echo "  If you use Hyprland, source: $TARGET_DIR/integrations/hyprland/desktop-clock.conf"
fi

echo ""
echo "Installation complete!"
echo "  Start desktop clock:  qs -c desktop-clock"
echo "  Open Control Centre:  qs -c desktop-clock ipc call settings toggle"
