// M3Switch.qml — Material Design 3 pill toggle switch.
import QtQuick

Item {
    id: root

    required property var m3
    property bool checked: false
    property bool enabled: true
    signal toggled(bool newValue)

    implicitWidth: 52
    implicitHeight: 32
    opacity: enabled ? 1.0 : 0.45

    Rectangle {
        id: track
        anchors.fill: parent
        radius: 16
        color: root.checked ? root.m3.primary : root.m3.surfaceContainerHighest
        border.width: root.checked ? 0 : 2
        border.color: mouseArea.containsMouse ? root.m3.onSurfaceVariant : root.m3.outline

        Behavior on color { ColorAnimation { duration: 150 } }
        Behavior on border.color { ColorAnimation { duration: 150 } }

        // Hover halo
        Rectangle {
            width: 40
            height: 40
            radius: 20
            anchors.centerIn: thumb
            color: root.checked ? root.m3.primary : root.m3.onSurface
            opacity: mouseArea.pressed ? 0.16 : (mouseArea.containsMouse ? 0.08 : 0.0)
            Behavior on opacity { NumberAnimation { duration: 120 } }
        }

        Rectangle {
            id: thumb
            width: mouseArea.pressed ? 28 : (root.checked ? 24 : 16)
            height: width
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            x: root.checked ? (parent.width - width - 4) : (mouseArea.pressed ? 2 : 8)
            color: root.checked ? root.m3.onPrimary : root.m3.outline

            Behavior on x { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
            Behavior on width { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            Behavior on color { ColorAnimation { duration: 150 } }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}

