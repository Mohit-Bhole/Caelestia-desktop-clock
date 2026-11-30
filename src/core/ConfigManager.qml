// ConfigManager.qml — XDG-aware JSON configuration loader, migrator, validator, and saver.
import QtQuick
import Quickshell
import Quickshell.Io
import "../utils"

QtObject {
    id: root

    required property ThemeManager themeManager

    // ── Paths (XDG-compliant, no hardcoded usernames) ─────────────────────────
    readonly property string homeDir: Quickshell.env("HOME") || "/tmp"
    readonly property string xdgConfigHome: Quickshell.env("XDG_CONFIG_HOME") || (homeDir + "/.config")
    readonly property string xdgStateHome:  Quickshell.env("XDG_STATE_HOME")  || (homeDir + "/.local/state")
    readonly property string configPath: xdgConfigHome + "/quickshell/desktop-clock/config.json"

    // ── Status ────────────────────────────────────────────────────────────────
    property bool loaded: false
    property bool migratedFromLegacy: false
    property string lastError: ""
    property string lastSavedAt: ""
    property bool _internalSaveInFlight: false

    // ── Canonical defaults ────────────────────────────────────────────────────
    readonly property var defaults: ({
        general: {
            theme: "mond",
            time_format: "12h",
            show_seconds: true,
            show_date: true,
            show_weekday: true
        },
        position: {
            anchor: "bottom-left",
            margin_x: 110,
            margin_y: 38
        },
        colors: {
            source: "preset",
            scheme: "catppuccin",
            flavour: "mocha",
            custom: {
                primary: "#C2C1FF",
                text: "#E5E1E7",
                muted: "#B4B2CE",
                shadow: "#000000"
            }
        },
        appearance: {
            scale: 1.0,
            font_family: "",
            panel: {
                enabled: false,
                blur: false,
                opacity: 0.72,
                radius: 24,
                border: false
            },
            shadow: {
                enabled: true,
                color: "#000000",
                opacity: 0.35
            }
        },
        preview: {
            background: "wallpaper",
            custom_image: ""
        },
        theme_overrides: ({})
    })

    // Active validated configuration object
    property var config: deepClone(defaults)

    // Convenience reactive getters
    readonly property string theme:        config.general.theme
    readonly property string timeFormat:   config.general.time_format
    readonly property bool   showSeconds:  config.general.show_seconds
    readonly property bool   showDate:     config.general.show_date
    readonly property bool   showWeekday:  config.general.show_weekday

    readonly property string anchor:       config.position.anchor
    readonly property int    marginX:      config.position.margin_x
    readonly property int    marginY:      config.position.margin_y

    readonly property string colorSource:  config.colors.source
    readonly property string colorScheme:  config.colors.scheme
    readonly property string colorFlavour: config.colors.flavour
    readonly property var    customColors: config.colors.custom

    readonly property real   scale:        config.appearance.scale
    readonly property string fontFamily:   config.appearance.font_family
    readonly property var    panelConfig:  config.appearance.panel
    readonly property var    shadowConfig: config.appearance.shadow
    readonly property var    previewConfig: config.preview || defaults.preview
    readonly property var    themeOverrides: config.theme_overrides || ({})

    // ── FileView for live reload and atomic persistence ───────────────────────
    readonly property FileView _fileView: FileView {
        id: cfgFile
        path: root.configPath
        blockLoading: true
        atomicWrites: true
        watchChanges: true
        printErrors: false

        onLoaded: {
            root._applyRawText(cfgFile.text())
        }

        onLoadFailed: function(error) {
            if (error === FileViewError.FileNotFound) {
                root.lastError = ""
                root.config = root.deepClone(root.defaults)
                root.loaded = true
            } else {
                root.lastError = "Failed to read config (" + FileViewError.toString(error) + "); using defaults."
                root.config = root.deepClone(root.defaults)
                root.loaded = true
            }
        }

        onFileChanged: {
            if (root._internalSaveInFlight) {
                root._internalSaveInFlight = false
                return
            }
            reload()
        }

        onSaved: {
            root.lastError = ""
            root.lastSavedAt = Qt.formatDateTime(new Date(), "HH:mm:ss")
        }

        onSaveFailed: function(error) {
            root._internalSaveInFlight = false
            root.lastError = "Failed to save config: " + FileViewError.toString(error)
        }
    }

    Component.onCompleted: {
        // Trigger initial synchronous parse if FileView already loaded via blockLoading
        var txt = cfgFile.text()
        if (txt && txt.length > 0 && !loaded) {
            _applyRawText(txt)
        }
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    function deepClone(obj) {
        return JSON.parse(JSON.stringify(obj))
    }

    function deepMerge(base, overlay) {
        var out = deepClone(base)
        if (!overlay || typeof overlay !== "object" || Array.isArray(overlay))
            return out
        var keys = Object.keys(overlay)
        for (var i = 0; i < keys.length; i++) {
            var k = keys[i]
            var v = overlay[k]
            if (v !== null && typeof v === "object" && !Array.isArray(v)
                    && out[k] !== null && typeof out[k] === "object" && !Array.isArray(out[k])) {
                out[k] = deepMerge(out[k], v)
            } else if (v !== undefined) {
                out[k] = v
            }
        }
        return out
    }

    function migrateLegacy(raw) {
        var migrated = deepClone(raw)
        var wasLegacy = false

        // Legacy top-level keys -> general.*
        if (!migrated.general)
            migrated.general = {}

        if (raw.theme !== undefined && migrated.general.theme === undefined) {
            migrated.general.theme = themeManager.normalizeId(raw.theme)
            wasLegacy = true
        }
        if (raw.timeFormat !== undefined && migrated.general.time_format === undefined) {
            migrated.general.time_format = raw.timeFormat
            wasLegacy = true
        }
        if (raw.showSeconds !== undefined && migrated.general.show_seconds === undefined) {
            migrated.general.show_seconds = Boolean(raw.showSeconds)
            wasLegacy = true
        }

        // Legacy position.left / position.bottom -> position.margin_x / margin_y
        if (raw.position) {
            if (!migrated.position)
                migrated.position = {}
            if (raw.position.left !== undefined && migrated.position.margin_x === undefined) {
                migrated.position.margin_x = Number(raw.position.left)
                wasLegacy = true
            }
            if (raw.position.bottom !== undefined && migrated.position.margin_y === undefined) {
                migrated.position.margin_y = Number(raw.position.bottom)
                wasLegacy = true
            }
        }

        // Legacy textShadow -> appearance.shadow
        if (raw.textShadow) {
            if (!migrated.appearance)
                migrated.appearance = {}
            if (!migrated.appearance.shadow)
                migrated.appearance.shadow = {}
            if (raw.textShadow.enabled !== undefined && migrated.appearance.shadow.enabled === undefined) {
                migrated.appearance.shadow.enabled = Boolean(raw.textShadow.enabled)
                wasLegacy = true
            }
            if (raw.textShadow.color !== undefined && migrated.appearance.shadow.color === undefined) {
                migrated.appearance.shadow.color = raw.textShadow.color
                wasLegacy = true
            }
        }

        // Clean legacy top-level keys on the in-memory object so saved JSON is clean
        if (wasLegacy) {
            delete migrated.theme
            delete migrated.timeFormat
            delete migrated.showSeconds
            delete migrated.textShadow
            if (migrated.position) {
                delete migrated.position.left
                delete migrated.position.bottom
            }
        }

        migratedFromLegacy = wasLegacy
        return migrated
    }

    function validate(cfg) {
        var validAnchors = [
            "bottom-left", "bottom-right", "bottom-center",
            "top-left", "top-right", "top-center",
            "left-center", "right-center", "center"
        ]
        var validSources = ["caelestia", "preset", "custom"]

        cfg.general.theme = themeManager.normalizeId(cfg.general.theme)
        cfg.general.time_format = cfg.general.time_format === "24h" ? "24h" : "12h"
        cfg.general.show_seconds = Boolean(cfg.general.show_seconds)
        cfg.general.show_date = cfg.general.show_date !== false
        cfg.general.show_weekday = cfg.general.show_weekday !== false

        if (validAnchors.indexOf(cfg.position.anchor) === -1)
            cfg.position.anchor = "bottom-left"
        cfg.position.margin_x = Math.max(0, Math.min(2000, Math.round(Number(cfg.position.margin_x) || 0)))
        cfg.position.margin_y = Math.max(0, Math.min(2000, Math.round(Number(cfg.position.margin_y) || 0)))

        if (validSources.indexOf(cfg.colors.source) === -1)
            cfg.colors.source = "preset"
        cfg.colors.scheme = String(cfg.colors.scheme || "catppuccin")
        cfg.colors.flavour = String(cfg.colors.flavour || "mocha")

        cfg.colors.custom.primary = ColorUtils.normalizeHex(cfg.colors.custom.primary, defaults.colors.custom.primary)
        cfg.colors.custom.text    = ColorUtils.normalizeHex(cfg.colors.custom.text,    defaults.colors.custom.text)
        cfg.colors.custom.muted   = ColorUtils.normalizeHex(cfg.colors.custom.muted,   defaults.colors.custom.muted)
        cfg.colors.custom.shadow  = ColorUtils.normalizeHex(cfg.colors.custom.shadow,  defaults.colors.custom.shadow)

        var sc = Number(cfg.appearance.scale)
        cfg.appearance.scale = isNaN(sc) ? 1.0 : Math.max(0.5, Math.min(2.0, Math.round(sc * 100) / 100))
        cfg.appearance.font_family = typeof cfg.appearance.font_family === "string" ? cfg.appearance.font_family : ""

        cfg.appearance.panel.enabled = Boolean(cfg.appearance.panel.enabled)
        cfg.appearance.panel.blur    = Boolean(cfg.appearance.panel.blur)
        var op = Number(cfg.appearance.panel.opacity)
        cfg.appearance.panel.opacity = isNaN(op) ? 0.72 : Math.max(0.05, Math.min(1.0, Math.round(op * 100) / 100))
        var rad = Number(cfg.appearance.panel.radius)
        cfg.appearance.panel.radius  = isNaN(rad) ? 24 : Math.max(0, Math.min(64, Math.round(rad)))
        cfg.appearance.panel.border  = Boolean(cfg.appearance.panel.border)

        cfg.appearance.shadow.enabled = Boolean(cfg.appearance.shadow.enabled)
        cfg.appearance.shadow.color   = ColorUtils.normalizeHex(cfg.appearance.shadow.color, "#000000")
        var sop = Number(cfg.appearance.shadow.opacity)
        cfg.appearance.shadow.opacity = isNaN(sop) ? 0.35 : Math.max(0.0, Math.min(1.0, Math.round(sop * 100) / 100))

        if (!cfg.preview || typeof cfg.preview !== "object" || Array.isArray(cfg.preview))
            cfg.preview = deepClone(defaults.preview)
        var validBg = ["wallpaper", "gradient", "custom"]
        if (validBg.indexOf(cfg.preview.background) === -1)
            cfg.preview.background = "wallpaper"
        cfg.preview.custom_image = typeof cfg.preview.custom_image === "string" ? cfg.preview.custom_image : ""

        if (!cfg.theme_overrides || typeof cfg.theme_overrides !== "object" || Array.isArray(cfg.theme_overrides))
            cfg.theme_overrides = {}

        return cfg
    }

    function _applyRawText(rawText) {
        if (!rawText || rawText.trim().length === 0) {
            config = deepClone(defaults)
            lastError = ""
            loaded = true
            return
        }

        try {
            var parsed = JSON.parse(rawText)
            var migrated = migrateLegacy(parsed)
            var merged = deepMerge(defaults, migrated)
            config = validate(merged)
            lastError = ""
            loaded = true
        } catch (e) {
            lastError = "Invalid JSON in config.json (" + e.message + "); using safe defaults without overwriting your file."
            config = deepClone(defaults)
            loaded = true
        }
    }

    // ── Public mutators ───────────────────────────────────────────────────────

    function update(mutatorFn) {
        var next = deepClone(config)
        mutatorFn(next)
        config = validate(next)
        save()
    }

    function setValue(dotPath, value) {
        update(function(next) {
            var parts = dotPath.split(".")
            var obj = next
            for (var i = 0; i < parts.length - 1; i++) {
                if (!obj[parts[i]] || typeof obj[parts[i]] !== "object")
                    obj[parts[i]] = {}
                obj = obj[parts[i]]
            }
            obj[parts[parts.length - 1]] = value
        })
    }

    function getThemeOverride(themeId, key, fallback) {
        var t = themeOverrides[themeId]
        if (t && t[key] !== undefined && t[key] !== null)
            return t[key]
        return fallback
    }

    function setThemeOverride(themeId, key, value) {
        update(function(next) {
            if (!next.theme_overrides)
                next.theme_overrides = {}
            if (!next.theme_overrides[themeId])
                next.theme_overrides[themeId] = {}
            if (value === undefined || value === null || value === "") {
                delete next.theme_overrides[themeId][key]
                if (Object.keys(next.theme_overrides[themeId]).length === 0)
                    delete next.theme_overrides[themeId]
            } else {
                next.theme_overrides[themeId][key] = value
            }
        })
    }

    function clearThemeOverrides(themeId) {
        update(function(next) {
            if (next.theme_overrides && next.theme_overrides[themeId])
                delete next.theme_overrides[themeId]
        })
    }

    function save() {
        _internalSaveInFlight = true
        cfgFile.setText(JSON.stringify(config, null, 4) + "\n")
    }

    function reload() {
        cfgFile.reload()
    }

    function resetToDefaults() {
        config = deepClone(defaults)
        migratedFromLegacy = false
        save()
    }
}

