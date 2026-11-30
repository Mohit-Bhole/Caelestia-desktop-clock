#!/usr/bin/env sh
# Install Caelestia Desktop Clock into $XDG_CONFIG_HOME/quickshell/desktop-clock.
# - Preserves existing user config.json.
# - Installs .desktop application entry into $XDG_DATA_HOME/applications/.
# - Configures Caelestia (~/.config/caelestia/hypr-user.lua) or Hyprland (hyprland.conf)
#   idempotently without touching existing user rules.
# - Starts the clock in the background if not already running.
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/.." && pwd)"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"

TARGET_DIR="$CONFIG_HOME/quickshell/desktop-clock"
APPS_DIR="$DATA_HOME/applications"
DESKTOP_FILE="$APPS_DIR/caelestia-desktop-clock.desktop"

CAELESTIA_DIR="$CONFIG_HOME/caelestia"
CAELESTIA_HYPR_LUA="$CAELESTIA_DIR/hypr-user.lua"
HYPR_CONF="$CONFIG_HOME/hypr/hyprland.conf"

HYPR_BEGIN="# >>> caelestia-desktop-clock >>>"
HYPR_END="# <<< caelestia-desktop-clock <<<"

LUA_BLUR_BEGIN="-- >>> caelestia-desktop-clock-blur >>>"
LUA_BLUR_END="-- <<< caelestia-desktop-clock-blur <<<"
LUA_EXEC_BEGIN="-- >>> caelestia-desktop-clock-exec >>>"
LUA_EXEC_END="-- <<< caelestia-desktop-clock-exec <<<"

if ! command -v qs >/dev/null 2>&1; then
    echo "Error: Quickshell (qs) is required but not found in PATH." >&2
    exit 1
fi

mkdir -p "$TARGET_DIR"

if [ "$REPO_ROOT" = "$TARGET_DIR" ]; then
    echo "Installing in-place at $TARGET_DIR"
else
    echo "Installing Caelestia Desktop Clock to $TARGET_DIR ..."
    for item in shell.qml settings.qml src config scripts integrations docs assets README.md CHANGELOG.md CONTRIBUTING.md; do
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

# 1. Install .desktop application entry so it appears in app launchers
mkdir -p "$APPS_DIR"
sed "s|\${XDG_CONFIG_HOME:-\$HOME/.config}/quickshell/desktop-clock|$TARGET_DIR|g" \
    "$TARGET_DIR/integrations/desktop/caelestia-desktop-clock.desktop" > "$DESKTOP_FILE"
if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
fi
echo "Installed application entry at $DESKTOP_FILE"

# 2. Caelestia Lua Hyprland user config (~/.config/caelestia/hypr-user.lua)
if [ -d "$CAELESTIA_DIR" ]; then
    [ -f "$CAELESTIA_HYPR_LUA" ] || : > "$CAELESTIA_HYPR_LUA"

    if grep -q "desktop-clock-blur" "$CAELESTIA_HYPR_LUA"; then
        echo "Caelestia blur rule already present in $CAELESTIA_HYPR_LUA (left untouched)"
    else
        cat <<EOF >> "$CAELESTIA_HYPR_LUA"

$LUA_BLUR_BEGIN
hl.layer_rule({
    name = "desktop-clock-blur",
    match = { namespace = "^desktop-clock\$" },
    blur = true,
    blur_popups = true,
    ignore_alpha = 0.15,
})
$LUA_BLUR_END
EOF
        echo "Added blur layer rule to $CAELESTIA_HYPR_LUA"
    fi

    if grep -q 'qs -c desktop-clock' "$CAELESTIA_HYPR_LUA"; then
        echo "Caelestia autostart already present in $CAELESTIA_HYPR_LUA (left untouched)"
    else
        cat <<EOF >> "$CAELESTIA_HYPR_LUA"

$LUA_EXEC_BEGIN
hl.on("hyprland.start", function()
    hl.exec_cmd("qs -c desktop-clock")
end)
$LUA_EXEC_END
EOF
        echo "Added desktop clock autostart to $CAELESTIA_HYPR_LUA"
    fi
fi

# 3. Standard Hyprland config (~/.config/hypr/hyprland.conf), if present
if [ -f "$HYPR_CONF" ]; then
    if grep -qF "$HYPR_BEGIN" "$HYPR_CONF" || grep -q "desktop-clock" "$HYPR_CONF"; then
        echo "Hyprland integration already present in $HYPR_CONF (left untouched)"
    else
        printf '\n%s\nsource = %s/integrations/hyprland/desktop-clock.conf\n%s\n' \
            "$HYPR_BEGIN" "$TARGET_DIR" "$HYPR_END" >> "$HYPR_CONF"
        echo "Added Hyprland integration to $HYPR_CONF"
    fi
fi

# 4. Start the clock now if a Wayland display is active and it isn't already running
if [ -n "${WAYLAND_DISPLAY:-}" ]; then
    if pgrep -f "qs -c desktop-clock" >/dev/null 2>&1; then
        echo "Desktop clock is already running."
    else
        nohup qs -c desktop-clock >/dev/null 2>&1 &
        echo "Started desktop clock in the background."
    fi
fi

echo ""
echo "Installation complete!"
echo "  Launch Control Centre from your app launcher: Caelestia Desktop Clock"
echo "  Or via terminal:  qs -c desktop-clock ipc call settings toggle"
