#!/usr/bin/env sh
# Validate a Desktop Clock JSON configuration file.
set -eu

CFG="${1:-${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/desktop-clock/config.json}"

if [ ! -f "$CFG" ]; then
    echo "Config file not found: $CFG" >&2
    exit 1
fi

if command -v jq >/dev/null 2>&1; then
    jq empty "$CFG"
elif command -v python3 >/dev/null 2>&1; then
    python3 -m json.tool "$CFG" >/dev/null
else
    echo "Neither jq nor python3 is installed to validate JSON." >&2
    exit 1
fi

echo "Valid JSON: $CFG"

