// AppearancePage.qml — Position anchor, margins, scale, typography, shadows, and panel background.
import QtQuick
import "../core"
import "../components"

Flickable {
    id: root

    required property var m3
    required property ConfigManager configManager

    contentWidth: width
    contentHeight: contentCol.implicitHeight + 32
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    readonly property var anchorList: [
        { id: "top-left",      label: "TL" },
        { id: "top-center",    label: "TC" },
        { id: "top-right",     label: "TR" },
        { id: "left-center",   label: "LC" },
        { id: "center",        label: "C"  },
        { id: "right-center",  label: "RC" },
        { id: "bottom-left",   label: "BL" },
        { id: "bottom-center", label: "BC" },
        { id: "bottom-right",  label: "BR" }
    ]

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
                text: "Appearance"
                color: root.m3.onSurface
                font.pixelSize: 26
                font.weight: Font.DemiBold
            }

            Text {
                text: "Adjust screen placement, size, typography, text shadows, and background panel."
                color: root.m3.onSurfaceVariant
                font.pixelSize: 13
            }
        }

        // Position & Margins
        M3Card {
            width: parent.width
            height: posCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: posCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 14

                Text {
                    text: "Position & Margins"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Row {
                    width: parent.width
                    spacing: 24

                    // 3x3 Visual Anchor Grid
                    Column {
                        spacing: 6

                        Text {
                            text: "Screen Anchor"
                            color: root.m3.onSurface
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }

                        Rectangle {
                            width: 150
                            height: 114
                            radius: 14
                            color: root.m3.surfaceContainerLow
                            border.width: 1
                            border.color: root.m3.outlineVariant

                            Grid {
                                anchors.centerIn: parent
                                columns: 3
                                spacing: 6

                                Repeater {
                                    model: root.anchorList

                                    delegate: Rectangle {
                                        required property var modelData
                                        readonly property bool selected: modelData.id === root.configManager.anchor

                                        width: 40
                                        height: 28
                                        radius: 8
                                        color: selected
                                            ? root.m3.primary
                                            : (anchMouse.containsMouse ? root.m3.surfaceContainerHighest : root.m3.surfaceContainerHigh)

                                        Behavior on color { ColorAnimation { duration: 120 } }

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.label
                                            color: selected ? root.m3.onPrimary : root.m3.onSurfaceVariant
                                            font.pixelSize: 11
                                            font.weight: Font.Bold
                                        }

                                        MouseArea {
                                            id: anchMouse
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: root.configManager.setValue("position.anchor", modelData.id)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Margin X / Y Sliders
                    Column {
                        width: parent.width - 174
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 12

                        SettingsRow {
                            width: parent.width
                            m3: root.m3
                            title: "Horizontal margin"
                            subtitle: "Offset from anchored horizontal edge"

                            M3Slider {
                                m3: root.m3
                                width: 210
                                from: 0
                                to: 500
                                stepSize: 2
                                suffix: "px"
                                value: root.configManager.marginX
                                onMoved: function(v) { root.configManager.setValue("position.margin_x", v) }
                            }
                        }

                        SettingsRow {
                            width: parent.width
                            m3: root.m3
                            title: "Vertical margin"
                            subtitle: "Offset from anchored vertical edge"

                            M3Slider {
                                m3: root.m3
                                width: 210
                                from: 0
                                to: 400
                                stepSize: 2
                                suffix: "px"
                                value: root.configManager.marginY
                                onMoved: function(v) { root.configManager.setValue("position.margin_y", v) }
                            }
                        }
                    }
                }
            }
        }

        // Size & Typography
        M3Card {
            width: parent.width
            height: typoCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: typoCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "Size & Typography"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    icon: "zoom_in"
                    title: "Clock scale"
                    subtitle: "Overall size multiplier for the desktop clock"

                    M3Slider {
                        m3: root.m3
                        width: 220
                        from: 0.5
                        to: 1.6
                        stepSize: 0.05
                        decimals: 2
                        suffix: "x"
                        value: root.configManager.scale
                        onMoved: function(v) { root.configManager.setValue("appearance.scale", v) }
                    }
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    icon: "font_download"
                    title: "Font family"
                    subtitle: "Leave blank to keep each theme's native font"

                    M3TextField {
                        width: 200
                        m3: root.m3
                        text: root.configManager.fontFamily
                        placeholder: "Theme default"
                        onCommitted: function(t) { root.configManager.setValue("appearance.font_family", t.trim()) }
                    }
                }

                // Quick font chips
                Flow {
                    width: parent.width
                    spacing: 8

                    Repeater {
                        model: [
                            { label: "Theme Default", val: "" },
                            { label: "Adwaita Sans", val: "Adwaita Sans" },
                            { label: "JetBrains Mono", val: "JetBrainsMono Nerd Font" },
                            { label: "CaskaydiaCove", val: "CaskaydiaCove Nerd Font" },
                            { label: "Serif", val: "Serif" }
                        ]

                        delegate: M3Button {
                            required property var modelData
                            readonly property bool active: root.configManager.fontFamily === modelData.val
                            m3: root.m3
                            text: modelData.label
                            variant: active ? "tonal" : "outlined"
                            onClicked: root.configManager.setValue("appearance.font_family", modelData.val)
                        }
                    }
                }
            }
        }

        // Text Shadow
        M3Card {
            width: parent.width
            height: shadowCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: shadowCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "Text Shadow"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    icon: "contrast"
                    title: "Enable text shadow"
                    subtitle: "Improve readability over bright or detailed wallpapers"

                    M3Switch {
                        m3: root.m3
                        checked: root.configManager.shadowConfig.enabled
                        onToggled: function(v) { root.configManager.setValue("appearance.shadow.enabled", v) }
                    }
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    title: "Shadow opacity"
                    subtitle: "Strength of the raised text shadow"

                    M3Slider {
                        m3: root.m3
                        width: 220
                        enabled: root.configManager.shadowConfig.enabled
                        from: 0.0
                        to: 1.0
                        stepSize: 0.05
                        decimals: 2
                        value: root.configManager.shadowConfig.opacity
                        onMoved: function(v) { root.configManager.setValue("appearance.shadow.opacity", v) }
                    }
                }

                ColorPicker {
                    width: parent.width
                    m3: root.m3
                    label: "Shadow colour"
                    value: root.configManager.shadowConfig.color
                    onColorSelected: function(hex) { root.configManager.setValue("appearance.shadow.color", hex) }
                }
            }
        }

        // Background Panel
        M3Card {
            width: parent.width
            height: panelCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: panelCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "Background Panel"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    icon: "rounded_corner"
                    title: "Show backdrop panel"
                    subtitle: "Render a rounded tonal container behind the clock (off = fully transparent)"

                    M3Switch {
                        m3: root.m3
                        checked: root.configManager.panelConfig.enabled
                        onToggled: function(v) { root.configManager.setValue("appearance.panel.enabled", v) }
                    }
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    title: "Panel opacity"
                    subtitle: "Transparency of the backdrop surface"

                    M3Slider {
                        m3: root.m3
                        width: 220
                        enabled: root.configManager.panelConfig.enabled
                        from: 0.1
                        to: 1.0
                        stepSize: 0.02
                        decimals: 2
                        value: root.configManager.panelConfig.opacity
                        onMoved: function(v) { root.configManager.setValue("appearance.panel.opacity", v) }
                    }
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    title: "Corner radius"
                    subtitle: "Roundness of the backdrop container"

                    M3Slider {
                        m3: root.m3
                        width: 220
                        enabled: root.configManager.panelConfig.enabled
                        from: 0
                        to: 48
                        stepSize: 2
                        suffix: "px"
                        value: root.configManager.panelConfig.radius
                        onMoved: function(v) { root.configManager.setValue("appearance.panel.radius", v) }
                    }
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    title: "Panel border"
                    subtitle: "Subtle 1px outline around the backdrop"

                    M3Switch {
                        m3: root.m3
                        enabled: root.configManager.panelConfig.enabled
                        checked: root.configManager.panelConfig.border
                        onToggled: function(v) { root.configManager.setValue("appearance.panel.border", v) }
                    }
                }
            }
        }
    }
}
