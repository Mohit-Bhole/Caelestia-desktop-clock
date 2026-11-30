// M3Card.qml — Material Design 3 tonal surface container.
import QtQuick

Rectangle {
    id: root

    required property var m3
    property int cornerRadius: 20
    property string surfaceRole: "surfaceContainer" // surfaceContainerLow | surfaceContainer | surfaceContainerHigh
    property bool outlined: false
    property bool interactive: false
    property bool hovered: false

    radius: cornerRadius
    color: {
        if (surfaceRole === "surfaceContainerLow")
            return m3.surfaceContainerLow
        if (surfaceRole === "surfaceContainerHigh")
            return m3.surfaceContainerHigh
        return m3.surfaceContainer
    }
    border.width: outlined ? 1 : 0
    border.color: m3.outlineVariant

    Behavior on color { ColorAnimation { duration: 160 } }
    Behavior on border.color { ColorAnimation { duration: 160 } }
}

