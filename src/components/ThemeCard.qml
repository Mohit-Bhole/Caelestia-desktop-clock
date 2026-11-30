// ThemeCard.qml — Material Design 3 preview card for a clock theme.
import QtQuick
import "../core"

Rectangle {
    id: root

    required property var m3
    required property ThemeManager themeManager
    required property ConfigManager configManager
    required property PaletteManager paletteManager
    required property ClockModel clockModel
    required property var themeInfo

    property bool isActive: false
    property bool isPreviewed: false

    signal previewRequested(string themeId)
    signal applyRequested(string themeId)

    radius: 22
    color: isPreviewed
        ? m3.surfaceContainerHigh
        : (cardMouse.containsMouse ? m3.surfaceContainerHigh : m3.surfaceContainer)
    border.width: isActive ? 2 : (isPreviewed ? 1.5 : 1)
    border.color: isActive
        ? m3.primary
        : (isPreviewed ? m3.secondary : m3.outlineVariant)

    Behavior on color { ColorAnimation { duration: 150 } }
    Behavior on border.color { ColorAnimation { duration: 150 } }

    Column {
        anchors.fill: parent
        anchors.margins: 12
        spacing: 10

        // Live preview stage (uses real desktop wallpaper or tonal gradient)
        Rectangle {
            width: parent.width
            height: parent.height - footerRow.height - 10
            radius: 16
            color: m3.surfaceContainerLow
            border.width: 1
            border.color: m3.outlineVariant
            clip: true

            ClockPreview {
                anchors.fill: parent
                themeManager: root.themeManager
                configManager: root.configManager
                paletteManager: root.paletteManager
                clockModel: root.clockModel
                themeId: root.themeInfo.id
                maxScale: 0.48
            }

            // Category pill
            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.margins: 8
                width: catTxt.implicitWidth + 14
                height: 22
                radius: 11
                color: Qt.rgba(0, 0, 0, 0.45)

                Text {
                    id: catTxt
                    anchors.centerIn: parent
                    text: root.themeInfo.category || ""
                    color: "#FFFFFF"
                    font.pixelSize: 10
                    font.weight: Font.Medium
                }
            }

            // Active status badge
            Rectangle {
                visible: root.isActive
                anchors.top: parent.top
                anchors.right: parent.right
                anchors.margins: 8
                width: badgeRow.implicitWidth + 16
                height: 24
                radius: 12
                color: root.m3.primary

                Row {
                    id: badgeRow
                    anchors.centerIn: parent
                    spacing: 4

                    M3Icon {
                        icon: "check_circle"
                        size: 14
                        filled: true
                        color: root.m3.onPrimary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: "Active"
                        color: root.m3.onPrimary
                        font.pixelSize: 11
                        font.weight: Font.Bold
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        // Footer: name, subtitle, and Apply button
        Item {
            id: footerRow
            width: parent.width
            height: 44

            Column {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - applyBtn.width - 8
                spacing: 2

                Text {
                    width: parent.width
                    text: root.themeInfo.name
                    color: root.m3.onSurface
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }

                Text {
                    width: parent.width
                    text: root.themeInfo.subtitle
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }

            M3Button {
                id: applyBtn
                m3: root.m3
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                text: root.isActive ? "Applied" : "Apply"
                variant: root.isActive ? "tonal" : "filled"
                enabled: !root.isActive
                onClicked: root.applyRequested(root.themeInfo.id)
            }
        }
    }

    MouseArea {
        id: cardMouse
        anchors.fill: parent
        anchors.bottomMargin: 56
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.previewRequested(root.themeInfo.id)
        onDoubleClicked: root.applyRequested(root.themeInfo.id)
    }
}
