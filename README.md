# Caelestia Desktop Clock

A native-feeling desktop clock companion for the **Caelestia** desktop environment and **Hyprland**, built with **Quickshell** and **Qt/QML** using **Material Design 3**.

![Caelestia Desktop Clock on Desktop](assets/screenshots/desktop.png)

## Control Centre

| Clocks Gallery | Appearance & Settings |
| :---: | :---: |
| ![Clocks Control Centre](assets/screenshots/control-centre.png) | ![Settings Panel](assets/screenshots/settings.png) |

## Features

- **13 Original Clock Designs**: Mond, Horizon, Neon Glass, Split, Orbit, Terminal, Atelier, Editorial, HUD, Analog, Zen, Flip, and Swiss.
- **Material Design 3 Control Centre**: Tonal dark surfaces, live theme spotlight, per-theme customisation, search & category filtering, and zero background UI overhead when closed.
- **Live Wallpaper Previews**: Theme previews render transparently over your active Caelestia desktop wallpaper (with tonal gradient and custom image fallbacks).
- **Caelestia Palette Integration**: Automatically syncs with Caelestia's `scheme.json` and dynamically discovers installed Caelestia preset schemes, plus a visual HSV + HEX custom colour picker.
- **Safe XDG Configuration**: Automatic migration from legacy `config.json` files, JSON validation, atomic writes, and live reload.

---

## Theme Gallery

### Minimal

| Mond | Horizon |
| :---: | :---: |
| ![Mond](assets/screenshots/mond.png) | ![Horizon](assets/screenshots/horizon.png) |
| Bold stacked hours and minutes with accent seconds and full date. | Clean horizontal time with weekday header and compact date footer. |

| Split | Zen |
| :---: | :---: |
| ![Split](assets/screenshots/split.png) | ![Zen](assets/screenshots/zen.png) |
| Separated `HOUR` and `MINUTE` columns with side details block. | Minimalist layout with vertical accent stroke and wide letter-spacing. |

### Typography

| Atelier | Editorial | Swiss |
| :---: | :---: | :---: |
| ![Atelier](assets/screenshots/atelier.png) | ![Editorial](assets/screenshots/editorial.png) | ![Swiss](assets/screenshots/swiss.png) |
| Italic serif weekday paired with light serif numerals. | Light serif numerals with italic minutes, hairline rule, and small-caps metadata. | Heavy sans-serif numerals anchored by a bold horizontal rule and accent dot. |

### Technical

| Neon Glass | Terminal | HUD |
| :---: | :---: | :---: |
| ![Neon Glass](assets/screenshots/neonglass.png) | ![Terminal](assets/screenshots/terminal.png) | ![HUD](assets/screenshots/hud.png) |
| Spaced uppercase weekday with baseline-aligned monospace seconds. | Monospace readout with `SYSTEM.TIME` header and shell-style date. | Corner brackets, monospace time, and live seconds progress bar. |

### Geometric & Retro

| Orbit | Analog | Flip |
| :---: | :---: | :---: |
| ![Orbit](assets/screenshots/orbit.png) | ![Analog](assets/screenshots/analog.png) | ![Flip](assets/screenshots/flip.png) |
| Minimal circular ring framing the time beside weekday and date. | Clean tick-marked dial with hour, minute, and second hands beside date. | Retro split-flap hour and minute cards with central hinge seam. |

---

## Dependencies

- **Required**: [Quickshell](https://quickshell.outfoxxed.me/) (`qs`), Qt6 Quick
- **Recommended**: `Material Symbols Rounded` font (for Control Centre icons), Hyprland (or any `wlr-layer-shell` Wayland compositor)
- **Optional**: Caelestia (for live `scheme.json`, preset schemes, and desktop wallpaper sync)

Check your environment anytime with:
```sh
./scripts/detect-dependencies.sh
```

## Installation

```sh
git clone https://github.com/Mohit-Bhole/Caelestia-desktop-clock.git
cd Caelestia-desktop-clock
./scripts/install.sh
```

The installer:
- Installs to `$XDG_CONFIG_HOME/quickshell/desktop-clock` and **never overwrites** an existing `config.json`.
- Installs a `.desktop` application entry (`$XDG_DATA_HOME/applications/caelestia-desktop-clock.desktop`) so **Caelestia Desktop Clock** is searchable from your application launcher.
- Adds the blur layer rule and autostart (`qs -c desktop-clock`) to `~/.config/caelestia/hypr-user.lua` (or `~/.config/hypr/hyprland.conf`) if not already present, leaving existing user rules untouched.
- Starts the desktop clock automatically.

To uninstall (preserving `config.json` by default; pass `--purge` to remove everything):
```sh
./scripts/uninstall.sh
```

`uninstall.sh` cleanly removes the `.desktop` entry and only the managed blocks added by `install.sh` without touching your other Hyprland/Caelestia settings.

## Usage

- **Application Launcher**: Search for **Caelestia Desktop Clock** to open the Control Centre.
- **Terminal / Keybind**:
```sh
# Start the transparent desktop clock
qs -c desktop-clock

# Toggle the Material Design 3 Control Centre via IPC
qs -c desktop-clock ipc call settings toggle

# Or launch the Control Centre standalone
qs -p ~/.config/quickshell/desktop-clock/settings.qml
```

Repository: [https://github.com/Mohit-Bhole/Caelestia-desktop-clock](https://github.com/Mohit-Bhole/Caelestia-desktop-clock)

## Configuration & Documentation

- [Configuration Guide](docs/CONFIGURATION.md)
- [Theme Reference](docs/THEMES.md)
- [Caelestia Integration](integrations/caelestia/README.md)
- [Troubleshooting](docs/TROUBLESHOOTING.md)

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) and [CHANGELOG.md](CHANGELOG.md).

## License

No `LICENSE` file has been added yet. Before publishing publicly on GitHub, choose an open-source license (for example **MIT** or **GPL-3.0**) and add a `LICENSE` file at the repository root.
