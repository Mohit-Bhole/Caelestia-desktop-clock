// ColorsPage.qml — Colour source configuration (Caelestia, Presets, Custom HEX).
import QtQuick
import "../core"
import "../components"

Flickable {
    id: root

    required property var m3
    required property ConfigManager configManager
    required property PaletteManager paletteManager

    contentWidth: width
    contentHeight: contentCol.implicitHeight + 32
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 24
        spacing: 18

        Column {
            width: parent.width
            spacing: 4

            Text {
                text: "Colours & Palettes"
                color: root.m3.onSurface
                font.pixelSize: 26
                font.weight: Font.DemiBold
            }

            Text {
                text: "Sync with Caelestia's dynamic palette, choose a preset scheme, or define custom HEX colours."
                color: root.m3.onSurfaceVariant
                font.pixelSize: 13
                wrapMode: Text.WordWrap
            }
        }

        // Source selector + live active swatches
        M3Card {
            width: parent.width
            height: sourceCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: sourceCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 14

                Text {
                    text: "Colour Source"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                M3SegmentedButton {
                    m3: root.m3
                    currentValue: root.configManager.colorSource
                    options: [
                        { value: "caelestia", label: "Caelestia" },
                        { value: "preset",    label: "Preset" },
                        { value: "custom",    label: "Custom" }
                    ]
                    onSelected: function(v) { root.configManager.setValue("colors.source", v) }
                }

                // Live resolved clock palette swatches
                Row {
                    spacing: 12

                    Repeater {
                        model: [
                            { name: "Accent",     col: root.paletteManager.clockAccent },
                            { name: "Foreground", col: root.paletteManager.clockForeground },
                            { name: "Muted",      col: root.paletteManager.clockMuted },
                            { name: "Shadow",     col: root.paletteManager.clockShadow }
                        ]

                        delegate: Row {
                            required property var modelData
                            spacing: 8

                            Rectangle {
                                width: 24
                                height: 24
                                radius: 8
                                color: modelData.col
                                border.width: 1
                                border.color: root.m3.outline
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Column {
                                anchors.verticalCenter: parent.verticalCenter
                                Text {
                                    text: modelData.name
                                    color: root.m3.onSurface
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                }
                                Text {
                                    text: modelData.col
                                    color: root.m3.onSurfaceVariant
                                    font.family: "monospace"
                                    font.pixelSize: 10
                                }
                            }
                        }
                    }
                }
            }
        }

        // ── CAELESTIA SOURCE PANEL ────────────────────────────────────────────
        M3Card {
            visible: root.configManager.colorSource === "caelestia"
            width: parent.width
            height: caelCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: caelCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 10

                Row {
                    spacing: 10

                    M3Icon {
                        icon: root.paletteManager.caelestiaAvailable ? "check_circle" : "warning"
                        size: 22
                        filled: true
                        color: root.paletteManager.caelestiaAvailable ? root.m3.primary : root.m3.error
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: root.paletteManager.caelestiaAvailable
                            ? ("Connected to Caelestia (" + root.paletteManager.caelestiaSchemeName + " / " + root.paletteManager.caelestiaFlavour + ")")
                            : "Caelestia scheme.json not detected"
                        color: root.m3.onSurface
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Text {
                    width: parent.width
                    text: root.paletteManager.caelestiaAvailable
                        ? ("Watching " + root.paletteManager.schemeJsonPath + " for live wallpaper & theme updates.")
                        : ("Expected at " + root.paletteManager.schemeJsonPath + ". Falling back safely to preset/custom colours.")
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }

        // ── PRESET SOURCE PANEL ───────────────────────────────────────────────
        M3Card {
            visible: root.configManager.colorSource === "preset"
            width: parent.width
            height: presetCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: presetCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 14

                Text {
                    text: "Preset Scheme"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    visible: root.paletteManager.schemeNames.length === 0
                    width: parent.width
                    text: root.paletteManager.discoveryDone
                        ? "No Caelestia preset schemes found on this system. Switch to Custom colours or install Caelestia."
                        : "Discovering available Caelestia schemes..."
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Flow {
                    visible: root.paletteManager.schemeNames.length > 0
                    width: parent.width
                    spacing: 8

                    Repeater {
                        model: root.paletteManager.schemeNames

                        delegate: M3Button {
                            required property string modelData
                            readonly property bool active: modelData === root.configManager.colorScheme
                            m3: root.m3
                            text: modelData
                            icon: active ? "check" : ""
                            variant: active ? "filled" : "outlined"
                            onClicked: {
                                var flavours = root.paletteManager.flavoursFor(modelData)
                                var nextFlavour = flavours.length > 0
                                    ? (flavours.indexOf(root.configManager.colorFlavour) !== -1 ? root.configManager.colorFlavour : flavours[0])
                                    : "default"
                                root.configManager.update(function(next) {
                                    next.colors.scheme = modelData
                                    next.colors.flavour = nextFlavour
                                })
                            }
                        }
                    }
                }

                // Flavour selector for the chosen scheme
                Column {
                    visible: root.paletteManager.flavoursFor(root.configManager.colorScheme).length > 0
                    width: parent.width
                    spacing: 8

                    Text {
                        text: "Flavour"
                        color: root.m3.onSurface
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }

                    Flow {
                        width: parent.width
                        spacing: 8

                        Repeater {
                            model: root.paletteManager.flavoursFor(root.configManager.colorScheme)

                            delegate: M3Button {
                                required property string modelData
                                readonly property bool active: modelData === root.configManager.colorFlavour
                                m3: root.m3
                                text: modelData
                                variant: active ? "tonal" : "outlined"
                                onClicked: root.configManager.setValue("colors.flavour", modelData)
                            }
                        }
                    }
                }
            }
        }

        // ── CUSTOM SOURCE PANEL ───────────────────────────────────────────────
        M3Card {
            visible: root.configManager.colorSource === "custom"
            width: parent.width
            height: customCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: customCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 14

                Text {
                    text: "Custom HEX Colours"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                ColorPicker {
                    width: parent.width
                    m3: root.m3
                    label: "Primary / Accent"
                    value: root.configManager.customColors.primary
                    onColorSelected: function(hex) { root.configManager.setValue("colors.custom.primary", hex) }
                }

                ColorPicker {
                    width: parent.width
                    m3: root.m3
                    label: "Foreground Text"
                    value: root.configManager.customColors.text
                    onColorSelected: function(hex) { root.configManager.setValue("colors.custom.text", hex) }
                }

                ColorPicker {
                    width: parent.width
                    m3: root.m3
                    label: "Muted / Secondary"
                    value: root.configManager.customColors.muted
                    onColorSelected: function(hex) { root.configManager.setValue("colors.custom.muted", hex) }
                }
            }
        }
    }
}
