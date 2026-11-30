// SettingsRow.qml — Consistent Material Design 3 settings row with title, subtitle, and control slot.
import QtQuick

Item {
    id: root

    required property var m3
    property string title: ""
    property string subtitle: ""
    property string icon: ""
    default property alias control: controlSlot.data

    implicitWidth: parent ? parent.width : 500
    implicitHeight: Math.max(52, textCol.implicitHeight + 16)

    Row {
        anchors.fill: parent
        spacing: 14

        M3Icon {
            visible: root.icon !== ""
            icon: root.icon
            size: 20
            color: root.m3.onSurfaceVariant
            anchors.verticalCenter: parent.verticalCenter
        }

        Column {
            id: textCol
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - controlSlot.width - (root.icon !== "" ? 48 : 16)
            spacing: 2

            Text {
                width: parent.width
                text: root.title
                color: root.m3.onSurface
                font.pixelSize: 14
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            Text {
                visible: root.subtitle !== ""
                width: parent.width
                text: root.subtitle
                color: root.m3.onSurfaceVariant
                font.pixelSize: 12
                wrapMode: Text.WordWrap
            }
        }

        Item {
            id: controlSlot
            width: childrenRect.width
            height: childrenRect.height
            anchors.verticalCenter: parent.verticalCenter
        }
    }
}

