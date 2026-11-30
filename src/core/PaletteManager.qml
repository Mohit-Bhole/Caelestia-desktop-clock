// PaletteManager.qml — Dynamic Caelestia scheme integration, preset discovery,
// custom HEX support, and Material Design 3 GUI surface palette.
import QtQuick
import Quickshell
import Quickshell.Io
import "../utils"

QtObject {
    id: root

    required property ConfigManager configManager

    // ── Caelestia runtime paths ───────────────────────────────────────────────
    readonly property string schemeJsonPath:    configManager.xdgStateHome + "/caelestia/scheme.json"
    readonly property string wallpaperPathFile: configManager.xdgStateHome + "/caelestia/wallpaper/path.txt"

    property string desktopWallpaperPath: ""
    property bool   caelestiaAvailable: false
    property string caelestiaSchemeName: ""
    property string caelestiaFlavour: ""
    property string caelestiaMode: "dark"
    property var    caelestiaColours: ({})

    // Dynamically discovered schemes directory & map: { "catppuccin": ["frappe","latte","macchiato","mocha"], ... }
    property string schemesBaseDir: ""
    property var    availableSchemes: ({})
    property var    schemeNames: []
    property bool   discoveryDone: false

    // Active preset file contents
    property var    presetColours: ({})

    // ── Material Design 3 Dark Fallback Palette ───────────────────────────────
    readonly property var m3Fallback: ({
        surface:                 "#111318",
        surfaceDim:              "#111318",
        surfaceBright:           "#37393E",
        surfaceContainerLowest:  "#0C0E13",
        surfaceContainerLow:     "#191C20",
        surfaceContainer:        "#1D2024",
        surfaceContainerHigh:    "#282A2F",
        surfaceContainerHighest: "#33353A",
        surfaceVariant:          "#44474F",
        onSurface:               "#E2E2E9",
        onSurfaceVariant:        "#C4C6D0",
        outline:                 "#8E9099",
        outlineVariant:          "#44474F",
        primary:                 "#ADC6FF",
        onPrimary:               "#102F60",
        primaryContainer:        "#2B4678",
        onPrimaryContainer:      "#D8E2FF",
        secondary:               "#BFC6DC",
        onSecondary:             "#293041",
        secondaryContainer:      "#3F4759",
        onSecondaryContainer:    "#DBE2F9",
        tertiary:                "#DEBCDF",
        onTertiary:              "#402843",
        error:                   "#FFB4AB",
        onError:                 "#690005",
        errorContainer:          "#93000A",
        onErrorContainer:        "#FFDAD6"
    })

    // ── Live MD3 GUI Palette (tracks Caelestia when available, independent of clock theme) ──
    readonly property var m3: {
        var c = caelestiaColours
        var fb = m3Fallback
        function pick(key) {
            if (caelestiaAvailable && c && c[key])
                return ColorUtils.normalizeHex(c[key], fb[key])
            return fb[key]
        }
        return ({
            surface:                 pick("surface"),
            surfaceDim:              pick("surfaceDim"),
            surfaceBright:           pick("surfaceBright"),
            surfaceContainerLowest:  pick("surfaceContainerLowest"),
            surfaceContainerLow:     pick("surfaceContainerLow"),
            surfaceContainer:        pick("surfaceContainer"),
            surfaceContainerHigh:    pick("surfaceContainerHigh"),
            surfaceContainerHighest: pick("surfaceContainerHighest"),
            surfaceVariant:          pick("surfaceVariant"),
            onSurface:               pick("onSurface"),
            onSurfaceVariant:        pick("onSurfaceVariant"),
            outline:                 pick("outline"),
            outlineVariant:          pick("outlineVariant"),
            primary:                 pick("primary"),
            onPrimary:               pick("onPrimary"),
            primaryContainer:        pick("primaryContainer"),
            onPrimaryContainer:      pick("onPrimaryContainer"),
            secondary:               pick("secondary"),
            onSecondary:             pick("onSecondary"),
            secondaryContainer:      pick("secondaryContainer"),
            onSecondaryContainer:    pick("onSecondaryContainer"),
            tertiary:                pick("tertiary"),
            onTertiary:              pick("onTertiary"),
            error:                   pick("error"),
            onError:                 pick("onError"),
            errorContainer:          pick("errorContainer"),
            onErrorContainer:        pick("onErrorContainer")
        })
    }

    // ── Resolved Clock Palette ────────────────────────────────────────────────
    readonly property var activeClockRaw: {
        var src = configManager.colorSource
        if (src === "custom")
            return configManager.customColors
        if (src === "caelestia") {
            if (caelestiaAvailable)
                return caelestiaColours
            // Graceful fallback to preset or custom if Caelestia is missing
            if (Object.keys(presetColours).length > 0)
                return presetColours
            return configManager.customColors
        }
        if (Object.keys(presetColours).length > 0)
            return presetColours
        return configManager.customColors
    }

    readonly property string clockAccent:     ColorUtils.normalizeHex(activeClockRaw.primary, "#C2C1FF")
    readonly property string clockForeground: ColorUtils.normalizeHex(activeClockRaw.text || activeClockRaw.onSurface, "#E5E1E7")
    readonly property string clockMuted:      ColorUtils.normalizeHex(activeClockRaw.subtext1 || activeClockRaw.muted || activeClockRaw.onSurfaceVariant, "#B4B2CE")
    readonly property string clockShadow:     ColorUtils.normalizeHex(configManager.shadowConfig.color || activeClockRaw.shadow, "#000000")

    // Helper for live preview of any theme (including per-theme colour overrides)
    function resolveForTheme(themeId) {
        var accentOverride = configManager.getThemeOverride(themeId, "accent", "")
        var fgOverride     = configManager.getThemeOverride(themeId, "foreground", "")
        var mutedOverride  = configManager.getThemeOverride(themeId, "muted", "")
        return ({
            accent:     ColorUtils.isValidHex(accentOverride) ? ColorUtils.normalizeHex(accentOverride) : clockAccent,
            foreground: ColorUtils.isValidHex(fgOverride)     ? ColorUtils.normalizeHex(fgOverride)     : clockForeground,
            muted:      ColorUtils.isValidHex(mutedOverride)  ? ColorUtils.normalizeHex(mutedOverride)  : clockMuted,
            shadow:     clockShadow
        })
    }

    function flavoursFor(scheme) {
        return availableSchemes[scheme] || []
    }

    function parsePreset(contents) {
        var result = {}
        if (!contents)
            return result
        var lines = contents.split("\n")
        for (var i = 0; i < lines.length; i++) {
            var parts = lines[i].trim().split(/\s+/)
            if (parts.length >= 2)
                result[parts[0]] = parts[1]
        }
        return result
    }

    // ── Caelestia wallpaper path watcher ──────────────────────────────────────
    readonly property FileView _wallpaperFile: FileView {
        id: wallpaperWatcher
        path: root.wallpaperPathFile
        blockLoading: true
        watchChanges: true
        printErrors: false

        onLoaded: root._updateWallpaperPath(wallpaperWatcher.text())
        onLoadFailed: root.desktopWallpaperPath = ""
        onFileChanged: reload()
    }

    function _updateWallpaperPath(txt) {
        var p = txt ? txt.trim() : ""
        desktopWallpaperPath = p
    }

    // ── Caelestia scheme.json watcher ─────────────────────────────────────────
    readonly property FileView _schemeFile: FileView {
        id: schemeWatcher
        path: root.schemeJsonPath
        blockLoading: true
        watchChanges: true
        printErrors: false

        onLoaded: root._parseSchemeJson(schemeWatcher.text())
        onLoadFailed: {
            root.caelestiaAvailable = false
            root.caelestiaColours = ({})
        }
        onFileChanged: reload()
    }

    function _parseSchemeJson(txt) {
        if (!txt || txt.trim().length === 0) {
            caelestiaAvailable = false
            return
        }
        try {
            var data = JSON.parse(txt)
            if (data && data.colours) {
                caelestiaColours = data.colours
                caelestiaSchemeName = data.name || "dynamic"
                caelestiaFlavour = data.flavour || "default"
                caelestiaMode = data.mode || "dark"
                caelestiaAvailable = true
            } else {
                caelestiaAvailable = false
            }
        } catch (e) {
            caelestiaAvailable = false
        }
    }

    // ── Preset scheme file watcher ────────────────────────────────────────────
    readonly property string activePresetPath: {
        if (!schemesBaseDir)
            return ""
        return schemesBaseDir + "/" + configManager.colorScheme + "/" + configManager.colorFlavour + "/dark.txt"
    }

    readonly property FileView _presetFile: FileView {
        id: presetWatcher
        path: root.activePresetPath
        blockLoading: true
        watchChanges: true
        printErrors: false

        onLoaded: root.presetColours = root.parsePreset(presetWatcher.text())
        onLoadFailed: root.presetColours = ({})
        onFileChanged: reload()
        onPathChanged: {
            if (path.length > 0)
                reload()
        }
    }

    // ── One-shot scheme directory discovery (no Python version hardcoding) ────
    readonly property Process _discoverProcess: Process {
        id: discoverProc
        command: [
            "sh", "-c",
            "BASE=''; " +
            "if command -v python3 >/dev/null 2>&1; then " +
            "  BASE=$(python3 -c 'import os, caelestia; print(os.path.join(os.path.dirname(os.path.realpath(caelestia.__file__)), \"data\", \"schemes\"))' 2>/dev/null); " +
            "fi; " +
            "if [ -z \"$BASE\" ] || [ ! -d \"$BASE\" ]; then " +
            "  for d in /usr/lib/python*/site-packages/caelestia/data/schemes /usr/share/caelestia/schemes; do " +
            "    if [ -d \"$d\" ]; then BASE=\"$d\"; break; fi; " +
            "  done; " +
            "fi; " +
            "if [ -n \"$BASE\" ] && [ -d \"$BASE\" ]; then " +
            "  echo \"BASE:$BASE\"; " +
            "  for s in \"$BASE\"/*/; do " +
            "    [ -d \"$s\" ] || continue; " +
            "    sn=$(basename \"$s\"); " +
            "    for f in \"$s\"*/; do " +
            "      [ -d \"$f\" ] || continue; " +
            "      fn=$(basename \"$f\"); " +
            "      [ -f \"$f/dark.txt\" ] && echo \"ITEM:$sn:$fn\"; " +
            "    done; " +
            "  done; " +
            "fi"
        ]
        running: true

        stdout: SplitParser {
            onRead: function(line) {
                var s = line.trim()
                if (s.indexOf("BASE:") === 0) {
                    root.schemesBaseDir = s.slice(5)
                } else if (s.indexOf("ITEM:") === 0) {
                    var parts = s.slice(5).split(":")
                    if (parts.length === 2) {
                        var map = root.availableSchemes
                        if (!map[parts[0]])
                            map[parts[0]] = []
                        if (map[parts[0]].indexOf(parts[1]) === -1)
                            map[parts[0]].push(parts[1])
                        root.availableSchemes = map
                    }
                }
            }
        }

        onExited: {
            var names = Object.keys(root.availableSchemes).sort()
            root.schemeNames = names
            root.discoveryDone = true
            if (root.activePresetPath.length > 0)
                presetWatcher.reload()
        }
    }

    Component.onCompleted: {
        var txt = schemeWatcher.text()
        if (txt && txt.length > 0)
            _parseSchemeJson(txt)
        var wp = wallpaperWatcher.text()
        if (wp && wp.length > 0)
            _updateWallpaperPath(wp)
    }
}

