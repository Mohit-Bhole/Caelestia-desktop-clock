#!/usr/bin/env sh
# Uninstall Caelestia Desktop Clock from $XDG_CONFIG_HOME/quickshell/desktop-clock.
# - Preserves user config.json unless --purge is passed.
# - Accurately removes only the managed caelestia-desktop-clock block from hyprland.conf.
set -eu

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
TARGET_DIR="$CONFIG_HOME/quickshell/desktop-clock"
HYPR_CONF="$CONFIG_HOME/hypr/hyprland.conf"

MARKER_BEGIN="# >>> caelestia-desktop-clock >>>"
MARKER_END="# <<< caelestia-desktop-clock <<<"

PURGE=0
if [ "${1:-}" = "--purge" ]; then
    PURGE=1
fi

# 1. Cleanly remove only the managed block from hyprland.conf if present
if [ -f "$HYPR_CONF" ] && grep -qF "$MARKER_BEGIN" "$HYPR_CONF"; then
    TMP_HYPR="$(mktemp)"
    awk -v begin="$MARKER_BEGIN" -v end="$MARKER_END" '
        $0 == begin { skip = 1; next }
        $0 == end   { skip = 0; next }
        !skip       { print }
    ' "$HYPR_CONF" > "$TMP_HYPR"
    cat "$TMP_HYPR" > "$HYPR_CONF"
    rm -f "$TMP_HYPR"
    echo "Removed caelestia-desktop-clock block from $HYPR_CONF"
fi

# 2. Remove application files
if [ ! -d "$TARGET_DIR" ]; then
    echo "Nothing to uninstall: $TARGET_DIR does not exist."
    exit 0
fi

if [ "$PURGE" -eq 1 ]; then
    rm -rf "$TARGET_DIR"
    echo "Removed $TARGET_DIR (including config.json)."
else
    for item in shell.qml settings.qml src config scripts integrations docs assets tests AGENTS.md README.md CHANGELOG.md CONTRIBUTING.md; do
        rm -rf "$TARGET_DIR/$item"
    done
    echo "Removed application files from $TARGET_DIR."
    if [ -f "$TARGET_DIR/config.json" ]; then
        echo "Preserved user configuration: $TARGET_DIR/config.json"
    fi
fi
