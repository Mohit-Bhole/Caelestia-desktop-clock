#!/usr/bin/env sh
# Automated validation suite for Caelestia Desktop Clock.
set -eu

SCRIPT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
REPO_ROOT="$(CDPATH= cd -- "$SCRIPT_DIR/../.." && pwd)"
cd "$REPO_ROOT"

PASS=0
FAIL=0

pass() { PASS=$((PASS + 1)); echo "  [PASS] $1"; }
fail() { FAIL=$((FAIL + 1)); echo "  [FAIL] $1" >&2; }

echo "1. JSON validation"
./scripts/validate-config.sh config/default.json >/dev/null && pass "config/default.json valid" || fail "config/default.json invalid"
if [ -f config.json ]; then
    ./scripts/validate-config.sh config.json >/dev/null && pass "config.json valid" || fail "config.json invalid"
fi

echo "2. Portability check (no hardcoded usernames or Python versions)"
if grep -rnE "aizen|python3\.14" src/ scripts/ shell.qml settings.qml >/dev/null 2>&1; then
    fail "Found hardcoded username or python3.14"
else
    pass "No hardcoded usernames or python3.14"
fi

echo "3. All 13 theme files exist"
THEME_COUNT=$(ls -1 src/themes/*.qml | wc -l)
if [ "$THEME_COUNT" -ge 13 ]; then
    pass "Found $THEME_COUNT theme QML files"
else
    fail "Expected >= 13 themes, found $THEME_COUNT"
fi

echo "4. Quickshell runtime check: shell.qml + IPC settings open/close"
LOG=$(mktemp)
qs -p "$REPO_ROOT/shell.qml" >"$LOG" 2>&1 &
QPID=$!
sleep 2
qs -p "$REPO_ROOT/shell.qml" ipc call settings open >/dev/null 2>&1 || true
sleep 1
qs -p "$REPO_ROOT/shell.qml" ipc call settings close >/dev/null 2>&1 || true
sleep 0.5
kill "$QPID" 2>/dev/null || true
wait "$QPID" 2>/dev/null || true

if grep -qE "ERROR|WARN scene:|invalidOverride|TypeError|ReferenceError" "$LOG"; then
    cat "$LOG"
    fail "shell.qml / IPC emitted QML warnings or errors"
else
    pass "shell.qml + IPC open/close ran with zero QML warnings"
fi
rm -f "$LOG"

echo "5. Quickshell runtime check: standalone settings.qml"
SLOG=$(mktemp)
timeout 3s qs -p "$REPO_ROOT/settings.qml" >"$SLOG" 2>&1 || true
if grep -qE "ERROR|WARN scene:|invalidOverride|TypeError|ReferenceError" "$SLOG"; then
    cat "$SLOG"
    fail "settings.qml emitted QML warnings or errors"
else
    pass "settings.qml loaded with zero QML warnings"
fi
rm -f "$SLOG"

echo "6. Broken config fallback check (isolated XDG_CONFIG_HOME)"
TMP_XDG=$(mktemp -d)
mkdir -p "$TMP_XDG/quickshell/desktop-clock"
printf '{ invalid json :::\n' > "$TMP_XDG/quickshell/desktop-clock/config.json"
BLOG=$(mktemp)
XDG_CONFIG_HOME="$TMP_XDG" timeout 2s qs -p "$REPO_ROOT/shell.qml" >"$BLOG" 2>&1 || true
if grep -qE "ERROR|WARN scene:|TypeError|ReferenceError" "$BLOG"; then
    cat "$BLOG"
    fail "Broken config caused QML errors"
else
    pass "Broken config fell back safely without QML errors"
fi
rm -rf "$TMP_XDG" "$BLOG"

echo "7. Installer & uninstaller integration check (isolated XDG_CONFIG_HOME & XDG_DATA_HOME)"
TMP_INST=$(mktemp -d)
TMP_DATA=$(mktemp -d)
mkdir -p "$TMP_INST/hypr" "$TMP_INST/caelestia"
printf '# User Hyprland Config\ngeneral { gaps_in = 5 }\n' > "$TMP_INST/hypr/hyprland.conf"
printf '%s\n' '-- User Caelestia Config' 'hl.layer_rule({ name = "desktop-clock-blur", match = { namespace = "^desktop-clock$" }, blur = true })' > "$TMP_INST/caelestia/hypr-user.lua"

WAYLAND_DISPLAY="" XDG_CONFIG_HOME="$TMP_INST" XDG_DATA_HOME="$TMP_DATA" ./scripts/install.sh >/dev/null

if [ -f "$TMP_DATA/applications/caelestia-desktop-clock.desktop" ]; then
    pass "install.sh created .desktop application entry"
else
    fail "install.sh did not create .desktop application entry"
fi

if grep -qF "# >>> caelestia-desktop-clock >>>" "$TMP_INST/hypr/hyprland.conf" && grep -qF "qs -c desktop-clock" "$TMP_INST/caelestia/hypr-user.lua"; then
    pass "install.sh inserted Hyprland & Caelestia autostart blocks"
else
    fail "install.sh did not insert Hyprland / Caelestia blocks"
fi

# Idempotency check
BEFORE_LINES=$(wc -l < "$TMP_INST/caelestia/hypr-user.lua")
WAYLAND_DISPLAY="" XDG_CONFIG_HOME="$TMP_INST" XDG_DATA_HOME="$TMP_DATA" ./scripts/install.sh >/dev/null
AFTER_LINES=$(wc -l < "$TMP_INST/caelestia/hypr-user.lua")
if [ "$BEFORE_LINES" -eq "$AFTER_LINES" ]; then
    pass "install.sh left existing Caelestia rules & autostart untouched on re-run"
else
    fail "install.sh duplicated Caelestia blocks on re-run"
fi

# Uninstall check (isolated XDG, no Wayland session)
WAYLAND_DISPLAY="" XDG_CONFIG_HOME="$TMP_INST" XDG_DATA_HOME="$TMP_DATA" ./scripts/uninstall.sh >/dev/null

if [ ! -f "$TMP_DATA/applications/caelestia-desktop-clock.desktop" ] && ! grep -q "caelestia-desktop-clock-exec" "$TMP_INST/caelestia/hypr-user.lua" && grep -q "desktop-clock-blur" "$TMP_INST/caelestia/hypr-user.lua" && grep -q "gaps_in = 5" "$TMP_INST/hypr/hyprland.conf"; then
    pass "uninstall.sh removed .desktop & only managed blocks, preserving user rules"
else
    fail "uninstall.sh did not cleanly restore hypr-user.lua / hyprland.conf"
fi
rm -rf "$TMP_INST" "$TMP_DATA"

echo "8. Dependency detection script"
./scripts/detect-dependencies.sh >/dev/null && pass "detect-dependencies.sh exited 0" || fail "detect-dependencies.sh failed"

echo ""
echo "Summary: $PASS passed, $FAIL failed"
[ "$FAIL" -eq 0 ]
