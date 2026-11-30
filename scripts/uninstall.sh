#!/usr/bin/env sh
# Uninstall Caelestia Desktop Clock from $XDG_CONFIG_HOME/quickshell/desktop-clock.
# - Preserves user config.json unless --purge is passed.
# - Removes the .desktop application entry.
# - Accurately removes only the managed blocks from hypr-user.lua and hyprland.conf.
set -eu

CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

TARGET_DIR="$CONFIG_HOME/quickshell/desktop-clock"
APPS_DIR="$DATA_HOME/applications"
DESKTOP_FILE="$APPS_DIR/caelestia-desktop-clock.desktop"

CAELESTIA_HYPR_LUA="$CONFIG_HOME/caelestia/hypr-user.lua"
HYPR_CONF="$CONFIG_HOME/hypr/hyprland.conf"

HYPR_BEGIN="# >>> caelestia-desktop-clock >>>"
HYPR_END="# <<< caelestia-desktop-clock <<<"
LUA_BLUR_BEGIN="-- >>> caelestia-desktop-clock-blur >>>"
LUA_BLUR_END="-- <<< caelestia-desktop-clock-blur <<<"
LUA_EXEC_BEGIN="-- >>> caelestia-desktop-clock-exec >>>"
LUA_EXEC_END="-- <<< caelestia-desktop-clock-exec <<<"

PURGE=0
if [ "${1:-}" = "--purge" ]; then
    PURGE=1
fi

remove_block() {
    file="$1"
    begin="$2"
    end="$3"
    if [ -f "$file" ] && grep -qF -- "$begin" "$file"; then
        tmp="$(mktemp)"
        awk -v b="$begin" -v e="$end" '
            $0 == b { skip = 1; next }
            $0 == e { skip = 0; next }
            !skip   { print }
        ' "$file" > "$tmp"
        cat "$tmp" > "$file"
        rm -f "$tmp"
        return 0
    fi
    return 1
}

# 1. Remove managed blocks from Caelestia hypr-user.lua
if remove_block "$CAELESTIA_HYPR_LUA" "$LUA_BLUR_BEGIN" "$LUA_BLUR_END"; then
    echo "Removed managed blur block from $CAELESTIA_HYPR_LUA"
fi
if remove_block "$CAELESTIA_HYPR_LUA" "$LUA_EXEC_BEGIN" "$LUA_EXEC_END"; then
    echo "Removed managed autostart block from $CAELESTIA_HYPR_LUA"
fi

# 2. Remove managed block from hyprland.conf
if remove_block "$HYPR_CONF" "$HYPR_BEGIN" "$HYPR_END"; then
    echo "Removed managed block from $HYPR_CONF"
fi

# 3. Remove .desktop application entry
if [ -f "$DESKTOP_FILE" ]; then
    rm -f "$DESKTOP_FILE"
    if command -v update-desktop-database >/dev/null 2>&1; then
        update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
    fi
    echo "Removed application entry $DESKTOP_FILE"
fi

# 4. Stop running desktop clock if active on a Wayland session
if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    pkill -f "qs -c desktop-clock" >/dev/null 2>&1 || true
fi

# 5. Remove application files
if [ ! -d "$TARGET_DIR" ]; then
    echo "Nothing to remove: $TARGET_DIR does not exist."
    exit 0
fi

if [ "$PURGE" -eq 1 ]; then
    rm -rf "$TARGET_DIR"
    echo "Removed $TARGET_DIR (including config.json)."
else
    for item in shell.qml settings.qml src config scripts integrations docs assets tests README.md CHANGELOG.md CONTRIBUTING.md; do
        rm -rf "$TARGET_DIR/$item"
    done
    echo "Removed application files from $TARGET_DIR."
    if [ -f "$TARGET_DIR/config.json" ]; then
        echo "Preserved user configuration: $TARGET_DIR/config.json"
    fi
fi
