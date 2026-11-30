# Contributing

Contributions are welcome!

## Guidelines
1. Follow the architecture in `AGENTS.md`: keep timekeeping (`ClockModel`), configuration (`ConfigManager`), palettes (`PaletteManager`), and theme layouts (`src/themes/*.qml`) separated.
2. New themes should implement the standard theme property contract (`accent`, `foreground`, `muted`, `shadowColor`, `shadowStyle`, `hour`, `minute`, `second`, `ampm`, `weekday`, `date`, `shortDate`, `showSeconds`, `showDate`, `showWeekday`, `is12h`, `themeScale`, `fontFamily`) and register in `src/core/ThemeManager.qml`.
3. Never hardcode usernames, home directories, or Python versions.
4. Validate changes with `qs -p shell.qml`, `qs -p settings.qml`, and `./tests/scripts/run-tests.sh` before submitting a pull request.

