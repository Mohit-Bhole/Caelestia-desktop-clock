// AdvancedPage.qml — Configuration diagnostics, reload, and safe reset-to-defaults.
import QtQuick
import "../core"
import "../components"

Flickable {
    id: root

    required property var m3
    required property ConfigManager configManager
    required property PaletteManager paletteManager

    signal resetRequested()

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
                text: "Advanced"
                color: root.m3.onSurface
                font.pixelSize: 26
                font.weight: Font.DemiBold
            }

            Text {
                text: "Configuration file management, environment diagnostics, and reset controls."
                color: root.m3.onSurfaceVariant
                font.pixelSize: 13
            }
        }

        // Configuration Status
        M3Card {
            width: parent.width
            height: cfgCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: cfgCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "Configuration File"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: "Path: " + root.configManager.configPath
                    color: root.m3.onSurface
                    font.family: "monospace"
                    font.pixelSize: 12
                    wrapMode: Text.WrapAnywhere
                }

                Text {
                    visible: root.configManager.lastSavedAt !== ""
                    text: "Last saved at " + root.configManager.lastSavedAt
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 12
                }

                Text {
                    visible: root.configManager.migratedFromLegacy
                    width: parent.width
                    text: "Migrated from legacy config.json format in memory; saving any setting writes the modern schema."
                    color: root.m3.secondary
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Text {
                    visible: root.configManager.lastError !== ""
                    width: parent.width
                    text: root.configManager.lastError
                    color: root.m3.error
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                Row {
                    spacing: 10

                    M3Button {
                        m3: root.m3
                        icon: "refresh"
                        text: "Reload from Disk"
                        variant: "tonal"
                        onClicked: root.configManager.reload()
                    }

                    M3Button {
                        m3: root.m3
                        icon: "save"
                        text: "Save Now"
                        variant: "outlined"
                        onClicked: root.configManager.save()
                    }
                }
            }
        }

        // Environment Diagnostics
        M3Card {
            width: parent.width
            height: diagCol.implicitHeight + 32
            m3: root.m3

            Column {
                id: diagCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 8

                Text {
                    text: "Caelestia & Environment Diagnostics"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: "Caelestia state: " + (root.paletteManager.caelestiaAvailable ? "Connected (" + root.paletteManager.schemeJsonPath + ")" : "Not found (optional)")
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 12
                    wrapMode: Text.WrapAnywhere
                }

                Text {
                    width: parent.width
                    text: "Preset schemes dir: " + (root.paletteManager.schemesBaseDir || "Not detected")
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 12
                    wrapMode: Text.WrapAnywhere
                }

                Text {
                    text: "Discovered schemes: " + root.paletteManager.schemeNames.length
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 12
                }

                Text {
                    text: "Wayland layer namespace: desktop-clock"
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 12
                }
            }
        }

        // Reset to defaults
        M3Card {
            width: parent.width
            height: resetCol.implicitHeight + 32
            m3: root.m3
            surfaceRole: "surfaceContainerLow"

            Column {
                id: resetCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 10

                Text {
                    text: "Reset Configuration"
                    color: root.m3.error
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: "Restore all settings, position, colours, and per-theme overrides to factory defaults."
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }

                M3Button {
                    m3: root.m3
                    icon: "restart_alt"
                    text: "Reset to Defaults"
                    variant: "danger"
                    onClicked: root.resetRequested()
                }
            }
        }
    }
}
