// M3TextField.qml — Material Design 3 outlined text input with validation state.
import QtQuick

Item {
    id: root

    required property var m3
    property string text: ""
    property string placeholder: ""
    property bool invalid: false
    property string errorText: ""
    signal edited(string newText)
    signal committed(string newText)

    implicitWidth: 200
    implicitHeight: invalid && errorText !== "" ? 58 : 40

    Rectangle {
        id: box
        width: parent.width
        height: 40
        radius: 12
        color: root.m3.surfaceContainerLow
        border.width: input.activeFocus ? 2 : 1
        border.color: root.invalid
            ? root.m3.error
            : (input.activeFocus ? root.m3.primary : root.m3.outline)

        Behavior on border.color { ColorAnimation { duration: 130 } }

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            verticalAlignment: TextInput.AlignVCenter
            color: root.m3.onSurface
            selectionColor: root.m3.primaryContainer
            selectedTextColor: root.m3.onPrimaryContainer
            font.pixelSize: 13
            clip: true
            text: root.text

            onTextEdited: root.edited(text)
            onEditingFinished: root.committed(text)

            Text {
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                text: root.placeholder
                color: root.m3.onSurfaceVariant
                font.pixelSize: 13
                opacity: 0.65
                visible: input.text.length === 0 && !input.activeFocus
            }
        }
    }

    Text {
        visible: root.invalid && root.errorText !== ""
        anchors.top: box.bottom
        anchors.topMargin: 4
        anchors.left: parent.left
        anchors.leftMargin: 8
        text: root.errorText
        color: root.m3.error
        font.pixelSize: 11
    }
}

