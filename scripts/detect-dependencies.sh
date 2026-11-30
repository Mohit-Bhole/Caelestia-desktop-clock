#!/usr/bin/env sh
# Detect runtime and optional dependencies for Caelestia Desktop Clock.
set -eu

echo "Checking Caelestia Desktop Clock dependencies..."

if command -v qs >/dev/null 2>&1; then
    echo "  [OK] Quickshell: $(command -v qs)"
else
    echo "  [MISSING] Quickshell (qs) — required runtime"
fi

if command -v Hyprland >/dev/null 2>&1 || [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    echo "  [OK] Hyprland detected"
else
    echo "  [INFO] Hyprland not detected (works on other wlroots compositors)"
fi

STATE_DIR="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia"
if [ -f "$STATE_DIR/scheme.json" ]; then
    echo "  [OK] Caelestia state detected: $STATE_DIR"
else
    echo "  [INFO] Caelestia state not found (optional; standalone mode works)"
fi

if command -v python3 >/dev/null 2>&1; then
    if python3 -c "import caelestia" 2>/dev/null; then
        echo "  [OK] Caelestia Python package detected"
    else
        echo "  [INFO] Caelestia Python package not installed (optional)"
    fi
fi

if fc-list : family | grep -qi "Material Symbols Rounded"; then
    echo "  [OK] Material Symbols Rounded font detected"
else
    echo "  [WARN] Material Symbols Rounded font not found — Control Centre icons may not render"
fi

