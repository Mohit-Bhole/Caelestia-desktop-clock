// M3SegmentedButton.qml — Material Design 3 segmented button group.
import QtQuick

Rectangle {
    id: root

    required property var m3
    // Array of { value: "...", label: "...", icon: "..." }
    property var options: []
    property string currentValue: ""
    signal selected(string value)

    implicitWidth: row.implicitWidth + 4
    implicitHeight: 40
    radius: 20
    color: m3.surfaceContainerLow
    border.width: 1
    border.color: m3.outlineVariant

    Row {
        id: row
        anchors.centerIn: parent
        spacing: 2

        Repeater {
            model: root.options

            delegate: Rectangle {
                required property var modelData
                readonly property bool isActive: modelData.value === root.currentValue

                width: Math.max(76, segContent.implicitWidth + 24)
                height: 34
                radius: 17
                color: isActive
                    ? root.m3.secondaryContainer
                    : (segMouse.containsMouse ? root.m3.surfaceContainerHigh : "transparent")

                Behavior on color { ColorAnimation { duration: 140 } }

                Row {
                    id: segContent
                    anchors.centerIn: parent
                    spacing: 6

                    M3Icon {
                        visible: isActive || Boolean(modelData.icon)
                        icon: isActive ? "check" : (modelData.icon || "")
                        size: 16
                        color: isActive ? root.m3.onSecondaryContainer : root.m3.onSurfaceVariant
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Text {
                        text: modelData.label
                        color: isActive ? root.m3.onSecondaryContainer : root.m3.onSurfaceVariant
                        font.pixelSize: 13
                        font.weight: isActive ? Font.DemiBold : Font.Medium
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: segMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.selected(modelData.value)
                }
            }
        }
    }
}

