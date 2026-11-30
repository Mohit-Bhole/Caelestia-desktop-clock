// M3Icon.qml — Material Symbols Rounded icon helper.
import QtQuick

Text {
    id: root

    property string icon: ""
    property int size: 20
    property bool filled: false

    text: icon
    font.family: "Material Symbols Rounded"
    font.pixelSize: size
    font.variableAxes: filled ? ({ "FILL": 1 }) : ({ "FILL": 0 })
    verticalAlignment: Text.AlignVCenter
    horizontalAlignment: Text.AlignHCenter
    renderType: Text.NativeRendering
}

