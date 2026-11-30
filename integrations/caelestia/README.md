# Caelestia Integration

Caelestia Desktop Clock is designed as a native companion to the Caelestia desktop environment.

## Active Palette Sync

When `colors.source` is set to `"caelestia"` (or for the Material Design 3 Control Centre surface tokens), the clock watches:

```
$XDG_STATE_HOME/caelestia/scheme.json
```

Whenever Caelestia updates its active colour scheme, the clock and Control Centre update automatically via `FileView`.

## Preset Scheme Discovery

At startup, `PaletteManager` runs a one-shot discovery check to locate Caelestia's `data/schemes` directory without hardcoding a Python version or distribution path. All installed `dark.txt` scheme/flavour combinations are exposed in the **Colours & Palettes** page.

## Live Desktop Wallpaper Previews

In the **Clocks** gallery, `PaletteManager` watches:

```
$XDG_STATE_HOME/caelestia/wallpaper/path.txt
```

This lets every theme preview render over your actual current desktop wallpaper. If Caelestia is not installed or no wallpaper is set, previews fall back to a Material Design 3 tonal gradient (or a custom image path).

## Independence

- No files in `/etc/xdg/quickshell/caelestia/` or Caelestia's Python package are modified.
- Clock settings are stored solely in `$XDG_CONFIG_HOME/quickshell/desktop-clock/config.json`.
- If Caelestia is absent, the clock falls back cleanly to custom/default colours.

