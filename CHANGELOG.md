# Changelog

## Unreleased (First Public Release Prep)
- Expanded theme collection from 7 to **13 original themes** (added Editorial, HUD, Analog, Zen, Flip, Swiss).
- Added live Caelestia desktop wallpaper previews (`$XDG_STATE_HOME/caelestia/wallpaper/path.txt`) with tonal gradient and custom image fallbacks.
- Added search and category filtering to the **Clocks** page.
- Built a Material Design 3 Control Centre (`SettingsWindow`) with Clocks, General, Appearance, Colours & Palettes, and Advanced pages.
- Added XDG-aware `ConfigManager` with legacy `config.json` migration, validation, atomic writes, and safe fallback on malformed JSON.
- Added dynamic Caelestia `scheme.json` and preset scheme discovery (`PaletteManager`).
- Added `install.sh`, `uninstall.sh`, `detect-dependencies.sh`, `validate-config.sh`, and documentation.

