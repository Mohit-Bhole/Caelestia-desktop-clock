# Configuration Guide

The Desktop Clock stores its preferences in:

```
$XDG_CONFIG_HOME/quickshell/desktop-clock/config.json
```

(Defaulting to `~/.config/quickshell/desktop-clock/config.json`).

Most users should configure the clock through the graphical Control Centre:

```sh
qs -c desktop-clock ipc call settings toggle
```

## Schema Overview

```json
{
    "general": {
        "theme": "mond",
        "time_format": "12h",
        "show_seconds": true,
        "show_date": true,
        "show_weekday": true
    },
    "position": {
        "anchor": "bottom-left",
        "margin_x": 110,
        "margin_y": 38
    },
    "colors": {
        "source": "preset",
        "scheme": "catppuccin",
        "flavour": "mocha",
        "custom": {
            "primary": "#C2C1FF",
            "text": "#E5E1E7",
            "muted": "#B4B2CE",
            "shadow": "#000000"
        }
    },
    "appearance": {
        "scale": 1.0,
        "font_family": "",
        "panel": {
            "enabled": false,
            "blur": false,
            "opacity": 0.72,
            "radius": 24,
            "border": false
        },
        "shadow": {
            "enabled": true,
            "color": "#000000",
            "opacity": 0.35
        }
    },
    "theme_overrides": {}
}
```

## Legacy Migration

Existing `config.json` files using `theme: "clock1"`, `timeFormat`, `showSeconds`, `position.left/bottom`, or `textShadow` are automatically migrated in memory on load. Saving any change from the Control Centre writes the updated schema without losing existing preferences.

