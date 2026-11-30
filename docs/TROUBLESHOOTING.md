# Troubleshooting

## Clock does not appear on screen
- Verify Quickshell is running: `pgrep -a qs`
- Launch in the foreground to inspect logs: `qs -c desktop-clock`
- Check your Hyprland compositor supports `wlr-layer-shell` (Hyprland does by default).

## Control Centre icons show boxes or missing glyphs
- Install the **Material Symbols Rounded** font (`ttf-material-symbols-variable-git` or equivalent).
- Verify with: `fc-list : family | grep -i "Material Symbols"`

## `qs -c desktop-clock ipc call settings toggle` does nothing
- Ensure the main clock instance is running (`qs -c desktop-clock`) before calling IPC.
- Alternatively, launch the Control Centre standalone:
  `qs -p ~/.config/quickshell/desktop-clock/settings.qml`

## Caelestia colours or wallpaper previews are not updating
- Run `./scripts/detect-dependencies.sh` to verify `$XDG_STATE_HOME/caelestia/scheme.json` and `wallpaper/path.txt` exist.
- If Caelestia is not installed, switch **Colour Source** to `Custom` and **Preview Background** to `Gradient` or `Custom`.

## Broken `config.json`
- Run `./scripts/validate-config.sh` to check JSON syntax.
- If `config.json` contains invalid JSON, the clock safely falls back to defaults without overwriting your file.

