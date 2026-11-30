// ClockPanel.qml — Optional rounded background panel for the desktop clock.
import QtQuick
import "../utils"

Rectangle {
    id: root

    property bool   panelEnabled: false
    property real   panelOpacity: 0.72
    property int    panelRadius:  24
    property bool   panelBorder:  false
    property string surfaceColor: "#161A1F"
    property string borderColor:  "#444850"

    visible: panelEnabled
    color: panelEnabled ? ColorUtils.withAlpha(surfaceColor, panelOpacity) : "transparent"
    radius: panelRadius
    border.width: panelEnabled && panelBorder ? 1 : 0
    border.color: ColorUtils.withAlpha(borderColor, 0.55)

    Behavior on color { ColorAnimation { duration: 180 } }
    Behavior on radius { NumberAnimation { duration: 150 } }
}

