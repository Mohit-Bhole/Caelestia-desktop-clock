// M3Slider.qml — Material Design 3 continuous/stepped slider with live value pill.
import QtQuick

Item {
    id: root

    required property var m3
    property real value: 0
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property string suffix: ""
    property int decimals: 0
    property bool enabled: true
    signal moved(real newValue)

    implicitWidth: 220
    implicitHeight: 36
    opacity: enabled ? 1.0 : 0.45

    readonly property real norm: {
        if (to <= from) return 0
        return Math.max(0, Math.min(1, (value - from) / (to - from)))
    }

    Row {
        anchors.fill: parent
        spacing: 12

        Item {
            id: trackArea
            width: parent.width - valueBadge.width - 12
            height: parent.height

            // Inactive track
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                anchors.right: parent.right
                height: 6
                radius: 3
                color: root.m3.surfaceContainerHighest
            }

            // Active track
            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                anchors.left: parent.left
                width: Math.max(6, root.norm * parent.width)
                height: 6
                radius: 3
                color: root.m3.primary
            }

            // Thumb
            Rectangle {
                id: handle
                width: dragArea.pressed ? 22 : 18
                height: width
                radius: width / 2
                anchors.verticalCenter: parent.verticalCenter
                x: Math.max(0, Math.min(parent.width - width, root.norm * (parent.width - width)))
                color: root.m3.primary
                border.width: 2
                border.color: root.m3.surfaceContainer

                Behavior on width { NumberAnimation { duration: 100 } }
            }

            MouseArea {
                id: dragArea
                anchors.fill: parent
                enabled: root.enabled
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor

                function commitX(mx) {
                    var ratio = Math.max(0, Math.min(1, mx / width))
                    var raw = root.from + ratio * (root.to - root.from)
                    if (root.stepSize > 0)
                        raw = Math.round(raw / root.stepSize) * root.stepSize
                    raw = Math.max(root.from, Math.min(root.to, raw))
                    var factor = Math.pow(10, root.decimals)
                    raw = Math.round(raw * factor) / factor
                    if (raw !== root.value)
                        root.moved(raw)
                }

                onPressed: function(mouse) { commitX(mouse.x) }
                onPositionChanged: function(mouse) {
                    if (pressed) commitX(mouse.x)
                }
            }
        }

        Rectangle {
            id: valueBadge
            width: 56
            height: 26
            radius: 8
            anchors.verticalCenter: parent.verticalCenter
            color: root.m3.surfaceContainerHigh

            Text {
                anchors.centerIn: parent
                text: root.value.toFixed(root.decimals) + root.suffix
                color: root.m3.onSurface
                font.pixelSize: 12
                font.weight: Font.Medium
            }
        }
    }
}

