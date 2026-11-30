// SettingsSidebar.qml — Material Design 3 navigation sidebar for the Control Centre.
import QtQuick
import "../core"
import "../components"

Rectangle {
    id: root

    required property var m3
    required property ThemeManager themeManager
    required property ConfigManager configManager
    required property PaletteManager paletteManager

    // "clocks" | "general" | "appearance" | "colors" | "advanced"
    property string currentPage: "clocks"
    signal navigate(string page)

    width: 248
    color: m3.surfaceContainerLow

    // Right divider
    Rectangle {
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: 1
        color: root.m3.outlineVariant
        opacity: 0.6
    }

    Column {
        anchors.fill: parent
        anchors.margins: 14
        spacing: 8

        // App Header
        Item {
            width: parent.width
            height: 64

            Row {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.leftMargin: 6
                spacing: 12

                Rectangle {
                    width: 40
                    height: 40
                    radius: 12
                    color: root.m3.primaryContainer

                    M3Icon {
                        anchors.centerIn: parent
                        icon: "schedule"
                        size: 22
                        filled: true
                        color: root.m3.onPrimaryContainer
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 1

                    Text {
                        text: "Desktop Clock"
                        color: root.m3.onSurface
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: "Caelestia Companion"
                        color: root.m3.onSurfaceVariant
                        font.pixelSize: 11
                    }
                }
            }
        }

        // Primary Destination: Clocks
        NavItem {
            width: parent.width
            m3: root.m3
            icon: "dashboard"
            label: "Clocks"
            active: root.currentPage === "clocks"
            onClicked: root.navigate("clocks")
        }

        // Divider + Settings section header
        Item {
            width: parent.width
            height: 24

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 2
                text: "SETTINGS"
                color: root.m3.onSurfaceVariant
                font.pixelSize: 11
                font.weight: Font.Bold
                font.letterSpacing: 1.1
            }
        }

        // Settings destinations
        NavItem {
            width: parent.width
            m3: root.m3
            icon: "tune"
            label: "General"
            active: root.currentPage === "general"
            onClicked: root.navigate("general")
        }

        NavItem {
            width: parent.width
            m3: root.m3
            icon: "style"
            label: "Appearance"
            active: root.currentPage === "appearance"
            onClicked: root.navigate("appearance")
        }

        NavItem {
            width: parent.width
            m3: root.m3
            icon: "palette"
            label: "Colours & Palettes"
            active: root.currentPage === "colors"
            onClicked: root.navigate("colors")
        }

        NavItem {
            width: parent.width
            m3: root.m3
            icon: "settings_suggest"
            label: "Advanced"
            active: root.currentPage === "advanced"
            onClicked: root.navigate("advanced")
        }
    }

    // Bottom status card
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 14
        height: statusCol.implicitHeight + 20
        radius: 14
        color: root.m3.surfaceContainer
        border.width: 1
        border.color: root.m3.outlineVariant

        Column {
            id: statusCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 10
            spacing: 4

            Row {
                spacing: 6

                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.paletteManager.caelestiaAvailable ? root.m3.primary : root.m3.outline
                }

                Text {
                    text: root.paletteManager.caelestiaAvailable ? "Caelestia Synced" : "Standalone Mode"
                    color: root.m3.onSurface
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
            }

            Text {
                text: "Active: " + root.themeManager.info(root.configManager.theme).name
                color: root.m3.onSurfaceVariant
                font.pixelSize: 11
            }
        }
    }

    component NavItem: Rectangle {
        id: navRoot
        required property var m3
        property string icon: ""
        property string label: ""
        property bool active: false
        signal clicked()

        height: 44
        radius: 22
        color: active
            ? m3.secondaryContainer
            : (navMouse.containsMouse ? m3.surfaceContainerHigh : "transparent")

        Behavior on color { ColorAnimation { duration: 140 } }

        Row {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 12

            M3Icon {
                icon: navRoot.icon
                size: 20
                filled: navRoot.active
                color: navRoot.active ? navRoot.m3.onSecondaryContainer : navRoot.m3.onSurfaceVariant
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: navRoot.label
                color: navRoot.active ? navRoot.m3.onSecondaryContainer : navRoot.m3.onSurfaceVariant
                font.pixelSize: 14
                font.weight: navRoot.active ? Font.DemiBold : Font.Medium
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        MouseArea {
            id: navMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: navRoot.clicked()
        }
    }
}
