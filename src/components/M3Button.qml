// M3Button.qml — Material Design 3 button (filled, tonal, outlined, text).
import QtQuick

Rectangle {
    id: root

    required property var m3
    property string text: ""
    property string icon: ""
    property string variant: "filled" // filled | tonal | outlined | text | danger
    property bool enabled: true
    signal clicked()

    implicitWidth: btnRow.implicitWidth + 28
    implicitHeight: 38
    radius: 19
    opacity: enabled ? 1.0 : 0.45

    color: {
        if (variant === "filled")
            return mouseArea.containsMouse ? Qt.lighter(m3.primary, 1.06) : m3.primary
        if (variant === "tonal")
            return mouseArea.containsMouse ? m3.surfaceContainerHighest : m3.secondaryContainer
        if (variant === "danger")
            return mouseArea.containsMouse ? Qt.lighter(m3.errorContainer, 1.1) : m3.errorContainer
        if (variant === "outlined" || variant === "text")
            return mouseArea.containsMouse ? m3.surfaceContainerHigh : "transparent"
        return m3.primary
    }

    border.width: variant === "outlined" ? 1 : 0
    border.color: m3.outline

    Behavior on color { ColorAnimation { duration: 140 } }

    Row {
        id: btnRow
        anchors.centerIn: parent
        spacing: 8

        M3Icon {
            visible: root.icon !== ""
            icon: root.icon
            size: 18
            color: root.fgColor
            anchors.verticalCenter: parent.verticalCenter
        }

        Text {
            visible: root.text !== ""
            text: root.text
            color: root.fgColor
            font.pixelSize: 13
            font.weight: Font.DemiBold
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    readonly property color fgColor: {
        if (variant === "filled") return m3.onPrimary
        if (variant === "tonal")  return m3.onSecondaryContainer
        if (variant === "danger") return m3.onErrorContainer
        return m3.primary
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: root.enabled
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

