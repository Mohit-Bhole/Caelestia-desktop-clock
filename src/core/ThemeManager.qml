// ThemeManager.qml — Registry, metadata, categories, and legacy ID mapping for all 13 clock themes.
import QtQuick

QtObject {
    id: root

    readonly property var categories: ["All", "Minimal", "Typography", "Technical", "Geometric", "Retro"]

    readonly property var themes: [
        {
            id: "mond",
            legacyId: "clock1",
            name: "Mond",
            category: "Minimal",
            subtitle: "Minimal stacked digits",
            description: "Bold stacked hours and minutes with accent seconds and full date.",
            file: "Mond.qml",
            defaultFont: "Sans",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: false
        },
        {
            id: "horizon",
            legacyId: "clock2",
            name: "Horizon",
            category: "Minimal",
            subtitle: "Wide light-weight layout",
            description: "Clean horizontal time with weekday header and compact date footer.",
            file: "Horizon.qml",
            defaultFont: "Sans",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        },
        {
            id: "neonglass",
            legacyId: "clock3",
            name: "Neon Glass",
            category: "Technical",
            subtitle: "Crisp monospace readout",
            description: "Spaced uppercase weekday with baseline-aligned monospace seconds.",
            file: "NeonGlass.qml",
            defaultFont: "monospace",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        },
        {
            id: "split",
            legacyId: "clock4",
            name: "Split",
            category: "Minimal",
            subtitle: "Labelled dual columns",
            description: "Separated HOUR and MINUTE columns with side details block.",
            file: "Split.qml",
            defaultFont: "Sans",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: false
        },
        {
            id: "orbit",
            legacyId: "clock5",
            name: "Orbit",
            category: "Geometric",
            subtitle: "Circular dial & date",
            description: "Minimal circular ring framing the time beside weekday and date.",
            file: "Orbit.qml",
            defaultFont: "Sans",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        },
        {
            id: "terminal",
            legacyId: "clock6",
            name: "Terminal",
            category: "Technical",
            subtitle: "System prompt style",
            description: "Monospace readout with SYSTEM.TIME header and shell-style date.",
            file: "Terminal.qml",
            defaultFont: "monospace",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: false
        },
        {
            id: "atelier",
            legacyId: "clock7",
            name: "Atelier",
            category: "Typography",
            subtitle: "Editorial serif typography",
            description: "Italic serif weekday paired with light serif numerals.",
            file: "Atelier.qml",
            defaultFont: "Serif",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        },
        {
            id: "editorial",
            legacyId: "",
            name: "Editorial",
            category: "Typography",
            subtitle: "Magazine hairline split",
            description: "Light serif numerals with italic minutes, hairline rule, and small-caps metadata.",
            file: "Editorial.qml",
            defaultFont: "Serif",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        },
        {
            id: "hud",
            legacyId: "",
            name: "HUD",
            category: "Technical",
            subtitle: "Tactical telemetry readout",
            description: "Corner brackets, monospace time, and live seconds progress bar.",
            file: "Hud.qml",
            defaultFont: "monospace",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        },
        {
            id: "analog",
            legacyId: "",
            name: "Analog",
            category: "Geometric",
            subtitle: "Classic circular clock face",
            description: "Clean tick-marked dial with hour, minute, and second hands beside date.",
            file: "Analog.qml",
            defaultFont: "Sans",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        },
        {
            id: "zen",
            legacyId: "",
            name: "Zen",
            category: "Minimal",
            subtitle: "Calm ink-bar composition",
            description: "Minimalist layout with vertical accent stroke and wide letter-spacing.",
            file: "Zen.qml",
            defaultFont: "Sans",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        },
        {
            id: "flip",
            legacyId: "",
            name: "Flip",
            category: "Retro",
            subtitle: "Split-flap card tiles",
            description: "Retro split-flap hour and minute cards with central hinge seam.",
            file: "Flip.qml",
            defaultFont: "Sans",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        },
        {
            id: "swiss",
            legacyId: "",
            name: "Swiss",
            category: "Typography",
            subtitle: "International typographic grid",
            description: "Heavy sans-serif numerals anchored by a bold horizontal rule and accent dot.",
            file: "Swiss.qml",
            defaultFont: "Sans",
            supportsFont: true,
            supportsDate: true,
            supportsWeekday: true
        }
    ]

    readonly property var legacyMap: ({
        "clock1": "mond",
        "clock2": "horizon",
        "clock3": "neonglass",
        "clock4": "split",
        "clock5": "orbit",
        "clock6": "terminal",
        "clock7": "atelier"
    })

    function normalizeId(id) {
        if (!id || typeof id !== "string")
            return "mond"
        var lower = id.trim().toLowerCase()
        if (legacyMap[lower])
            return legacyMap[lower]
        for (var i = 0; i < themes.length; i++) {
            if (themes[i].id === lower)
                return lower
        }
        return "mond"
    }

    function isValidTheme(id) {
        var norm = normalizeId(id)
        for (var i = 0; i < themes.length; i++) {
            if (themes[i].id === norm)
                return true
        }
        return false
    }

    function info(id) {
        var norm = normalizeId(id)
        for (var i = 0; i < themes.length; i++) {
            if (themes[i].id === norm)
                return themes[i]
        }
        return themes[0]
    }

    function fileFor(id) {
        return info(id).file
    }

    function sourceUrlFor(id) {
        return Qt.resolvedUrl("../themes/" + fileFor(id))
    }
}
