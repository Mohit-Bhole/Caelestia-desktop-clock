import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick

PanelWindow {
    id: root

    WlrLayershell.namespace: "desktop-clock"

    anchors {
        left: true
        bottom: true
    }

    margins {
        left: Number(root.cfg.position?.left ?? 110)
        bottom: Number(root.cfg.position?.bottom ?? 38)
    }

    implicitWidth: 800
    implicitHeight: 330

    color: "transparent"
    aboveWindows: false
    exclusionMode: ExclusionMode.Ignore
    focusable: false

    property var cfg: {
        try {
            return JSON.parse(configFile.text())
        } catch (e) {
            return ({
                theme: "clock1",
                timeFormat: "12h",
                showSeconds: true
            })
        }
    }

    function parsePreset(contents) {
        let result = {}
        for (let line of contents.split("\n")) {
            const parts = line.trim().split(/\s+/)
            if (parts.length >= 2)
                result[parts[0]] = parts[1]
        }
        return result
    }

    function hex(value, fallback) {
        if (!value)
            return fallback
        return value.startsWith("#") ? value : "#" + value
    }

    property var palette: {
        try {
            if (cfg.colors.source === "custom")
                return cfg.colors.custom

            if (cfg.colors.source === "caelestia") {
                const data = JSON.parse(schemeFile.text())
                return data.colours
            }

            return parsePreset(presetFile.text())
        } catch (e) {
            return ({})
        }
    }

    property string accent: hex(palette.primary, "#C2C1FF")
    property string foreground: hex(
        palette.text || palette.onSurface, "#E5E1E7"
    )
    property string muted: hex(
        palette.subtext1 || palette.onSurfaceVariant, "#B4B2CE"
    )
    property string shadowColor: hex(
        cfg.textShadow?.color, "#000000"
    )

    property string hourFormat: cfg.timeFormat === "24h" ? "HH" : "hh"
    property string hour: Qt.formatDateTime(clock.date, hourFormat)
    property string minute: Qt.formatDateTime(clock.date, "mm")
    property string second: Qt.formatDateTime(clock.date, "ss")
    property string ampm: Qt.formatDateTime(clock.date, "AP")
    property string weekday: Qt.formatDateTime(clock.date, "dddd")
    property string date: Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
    property string shortDate: Qt.formatDateTime(clock.date, "d MMM yyyy")

    property int shadowStyle: cfg.textShadow?.enabled === true
        ? Text.Raised : Text.Normal

    FileView {
        id: configFile
        path: "/home/aizen/.config/quickshell/desktop-clock/config.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }

    FileView {
        id: schemeFile
        path: "/home/aizen/.local/state/caelestia/scheme.json"
        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }

    FileView {
        id: presetFile

        path: "/usr/lib/python3.14/site-packages/caelestia/data/schemes/"
            + (cfg.colors?.scheme || "catppuccin") + "/"
            + (cfg.colors?.flavour || "mocha") + "/dark.txt"

        blockLoading: true
        watchChanges: true
        onFileChanged: reload()
    }

    SystemClock {
        id: clock
        precision: SystemClock.Seconds
    }

    Item {
        anchors.fill: parent

        // 01 — MOND MINIMAL
        Item {
            anchors.fill: parent
            visible: root.cfg.theme === "clock1"

            Column {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                spacing: -12

                Text {
                    text: root.hour
                    color: root.accent
                    font.pixelSize: 116
                    font.weight: Font.Bold
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Row {
                    spacing: 12

                    Text {
                        text: root.minute
                        color: root.foreground
                        font.pixelSize: 116
                        font.weight: Font.Bold
                        style: root.shadowStyle
                        styleColor: root.shadowColor
                    }

                    Column {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 16
                        spacing: 5

                        Text {
                            visible: root.cfg.showSeconds
                            text: root.second + " SEC"
                            color: root.accent
                            font.pixelSize: 22
                            font.weight: Font.Bold
                            style: root.shadowStyle
                            styleColor: root.shadowColor
                        }

                        Text {
                            visible: root.cfg.timeFormat !== "24h"
                            text: root.ampm
                            color: root.muted
                            font.pixelSize: 20
                            font.weight: Font.Bold
                        }
                    }
                }

                Text {
                    text: root.date
                    color: root.muted
                    font.pixelSize: 19
                    font.weight: Font.Medium
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }
            }
        }

        // 02 — HORIZON
        Item {
            anchors.fill: parent
            visible: root.cfg.theme === "clock2"

            Column {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                spacing: 3

                Text {
                    text: root.weekday
                    color: root.muted
                    font.pixelSize: 25
                    font.weight: Font.Medium
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Row {
                    spacing: 8

                    Text {
                        id: horizonTime
                        text: root.hour + ":" + root.minute
                        color: root.foreground
                        font.pixelSize: 116
                        font.weight: Font.Light
                        style: root.shadowStyle
                        styleColor: root.shadowColor
                    }

                    Column {
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 18
                        spacing: 4

                        Text {
                            visible: root.cfg.showSeconds
                            text: ":" + root.second
                            color: root.accent
                            font.pixelSize: 31
                            font.weight: Font.Bold
                            style: root.shadowStyle
                            styleColor: root.shadowColor
                        }

                        Text {
                            visible: root.cfg.timeFormat !== "24h"
                            text: root.ampm
                            color: root.muted
                            font.pixelSize: 19
                        }
                    }
                }

                Text {
                    text: root.shortDate
                    color: root.muted
                    font.pixelSize: 20
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }
            }
        }

        // 03 — NEON GLASS (transparent version)
        Item {
            anchors.fill: parent
            visible: root.cfg.theme === "clock3"

            Column {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                spacing: 12

                Text {
                    text: root.weekday.toUpperCase()
                    color: root.muted
                    font.pixelSize: 16
                    font.letterSpacing: 4
                    font.weight: Font.Bold
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Row {
                    spacing: 8

                    Text {
                        id: neonTime
                        text: root.hour + ":" + root.minute
                        color: root.foreground
                        font.family: "monospace"
                        font.pixelSize: 76
                        font.weight: Font.Bold
                        style: root.shadowStyle
                        styleColor: root.shadowColor
                    }

                    Text {
                        visible: root.cfg.showSeconds
                        text: ":" + root.second
                        color: root.accent
                        font.family: "monospace"
                        font.pixelSize: 39
                        anchors.baseline: neonTime.baseline
                        style: root.shadowStyle
                        styleColor: root.shadowColor
                    }

                    Text {
                        visible: root.cfg.timeFormat !== "24h"
                        text: root.ampm
                        color: root.accent
                        font.pixelSize: 20
                        anchors.baseline: neonTime.baseline
                    }
                }

                Text {
                    text: root.shortDate
                    color: root.muted
                    font.pixelSize: 18
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }
            }
        }

        // 04 — SPLIT
        Item {
            anchors.fill: parent
            visible: root.cfg.theme === "clock4"

            Row {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                spacing: 30

                Column {
                    spacing: 0

                    Text {
                        text: "HOUR"
                        color: root.accent
                        font.pixelSize: 16
                        font.letterSpacing: 3
                    }

                    Text {
                        text: root.hour
                        color: root.foreground
                        font.pixelSize: 120
                        font.weight: Font.Light
                        style: root.shadowStyle
                        styleColor: root.shadowColor
                    }
                }

                Column {
                    spacing: 0

                    Text {
                        text: "MINUTE"
                        color: root.accent
                        font.pixelSize: 16
                        font.letterSpacing: 3
                    }

                    Text {
                        text: root.minute
                        color: root.foreground
                        font.pixelSize: 120
                        font.weight: Font.Light
                        style: root.shadowStyle
                        styleColor: root.shadowColor
                    }
                }

                Column {
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 17
                    spacing: 6

                    Text {
                        visible: root.cfg.showSeconds
                        text: root.second
                        color: root.accent
                        font.pixelSize: 37
                        font.weight: Font.Bold
                    }

                    Text {
                        visible: root.cfg.timeFormat !== "24h"
                        text: root.ampm
                        color: root.muted
                        font.pixelSize: 19
                    }

                    Text {
                        text: root.shortDate
                        color: root.muted
                        font.pixelSize: 16
                    }
                }
            }
        }

        // 05 — ORBIT
        Item {
            anchors.fill: parent
            visible: root.cfg.theme === "clock5"

            Rectangle {
                width: 230
                height: 230
                radius: 115
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                color: "transparent"
                border.width: 3
                border.color: root.accent

                Rectangle {
                    width: 11
                    height: 11
                    radius: 6
                    color: root.accent
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    anchors.topMargin: -5
                }

                Column {
                    anchors.centerIn: parent
                    spacing: 6

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: root.hour + ":" + root.minute
                        color: root.foreground
                        font.pixelSize: 44
                        font.weight: Font.Light
                        style: root.shadowStyle
                        styleColor: root.shadowColor
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: root.cfg.showSeconds
                        text: root.second + " SEC"
                        color: root.accent
                        font.pixelSize: 19
                        font.weight: Font.Bold
                    }

                    Text {
                        anchors.horizontalCenter: parent.horizontalCenter
                        visible: root.cfg.timeFormat !== "24h"
                        text: root.ampm
                        color: root.muted
                        font.pixelSize: 15
                    }
                }
            }

            Column {
                anchors.left: parent.left
                anchors.leftMargin: 270
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 95
                spacing: 10

                Text {
                    text: root.weekday
                    color: root.accent
                    font.pixelSize: 30
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Text {
                    text: root.date
                    color: root.muted
                    font.pixelSize: 19
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }
            }
        }

        // 06 — TERMINAL
        Item {
            anchors.fill: parent
            visible: root.cfg.theme === "clock6"

            Column {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                spacing: 12

                Text {
                    text: "SYSTEM.TIME // LOCAL"
                    color: root.accent
                    font.family: "monospace"
                    font.pixelSize: 18
                    font.letterSpacing: 2
                }

                Text {
                    text: root.hour + ":" + root.minute
                        + (root.cfg.showSeconds ? ":" + root.second : "")
                        + (root.cfg.timeFormat !== "24h" ? " " + root.ampm : "")

                    color: root.foreground
                    font.family: "monospace"
                    font.pixelSize: 78
                    font.weight: Font.Medium
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Text {
                    text: "> " + root.date
                    color: root.muted
                    font.family: "monospace"
                    font.pixelSize: 18
                }
            }
        }

        // 07 — ATELIER
        Item {
            anchors.fill: parent
            visible: root.cfg.theme === "clock7"

            Column {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                spacing: 8

                Text {
                    text: root.weekday
                    color: root.accent
                    font.family: "Serif"
                    font.pixelSize: 28
                    font.italic: true
                }

                Row {
                    spacing: 8

                    Text {
                        id: atelierTime
                        text: root.hour + ":" + root.minute
                        color: root.foreground
                        font.family: "Serif"
                        font.pixelSize: 116
                        font.weight: Font.Light
                        style: root.shadowStyle
                        styleColor: root.shadowColor
                    }

                    Text {
                        visible: root.cfg.showSeconds
                        text: ":" + root.second
                        color: root.accent
                        font.family: "Serif"
                        font.pixelSize: 36
                        anchors.baseline: atelierTime.baseline
                    }

                    Text {
                        visible: root.cfg.timeFormat !== "24h"
                        text: root.ampm
                        color: root.muted
                        font.pixelSize: 19
                        anchors.baseline: atelierTime.baseline
                    }
                }

                Text {
                    text: root.shortDate
                    color: root.muted
                    font.family: "Serif"
                    font.pixelSize: 22
                }
            }
        }
    }
}
