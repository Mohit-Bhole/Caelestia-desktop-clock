// M3Dialog.qml — Material Design 3 modal confirmation dialog.
import QtQuick

Item {
    id: root

    required property var m3
    property bool open: false
    property string title: ""
    property string message: ""
    property string confirmText: "Confirm"
    property string cancelText: "Cancel"
    property bool destructive: false
    signal confirmed()
    signal cancelled()

    anchors.fill: parent
    visible: opacity > 0.01
    opacity: open ? 1.0 : 0.0
    z: 999

    Behavior on opacity { NumberAnimation { duration: 150 } }

    // Scrim
    Rectangle {
        anchors.fill: parent
        color: "#000000"
        opacity: 0.55

        MouseArea {
            anchors.fill: parent
            onClicked: root.cancelled()
        }
    }

    // Dialog surface
    Rectangle {
        width: Math.min(420, parent.width - 48)
        height: dialogCol.implicitHeight + 48
        anchors.centerIn: parent
        radius: 28
        color: root.m3.surfaceContainerHigh
        border.width: 1
        border.color: root.m3.outlineVariant

        MouseArea { anchors.fill: parent } // absorb clicks inside dialog

        Column {
            id: dialogCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: 24
            spacing: 16

            Text {
                width: parent.width
                text: root.title
                color: root.m3.onSurface
                font.pixelSize: 20
                font.weight: Font.DemiBold
                wrapMode: Text.WordWrap
            }

            Text {
                width: parent.width
                text: root.message
                color: root.m3.onSurfaceVariant
                font.pixelSize: 14
                lineHeight: 1.35
                wrapMode: Text.WordWrap
            }

            Row {
                anchors.right: parent.right
                spacing: 10

                M3Button {
                    m3: root.m3
                    text: root.cancelText
                    variant: "text"
                    onClicked: root.cancelled()
                }

                M3Button {
                    m3: root.m3
                    text: root.confirmText
                    variant: root.destructive ? "danger" : "filled"
                    onClicked: root.confirmed()
                }
            }
        }
    }
}
