// HUD — Theme 09
// Futuristic tactical telemetry readout with corner brackets and seconds progress bar.
import QtQuick

Item {
    id: root

    property string accent:      "#C2C1FF"
    property string foreground:  "#E5E1E7"
    property string muted:       "#B4B2CE"
    property string shadowColor: "#000000"
    property int    shadowStyle: Text.Normal

    property string hour:      ""
    property string minute:    ""
    property string second:    ""
    property string ampm:      ""
    property string weekday:   ""
    property string date:      ""
    property string shortDate: ""

    property bool   showSeconds: true
    property bool   showDate:    true
    property bool   showWeekday: true
    property bool   is12h:       true
    property real   themeScale:  1.0
    property string fontFamily:  ""

    implicitWidth:  layout.implicitWidth * themeScale
    implicitHeight: layout.implicitHeight * themeScale

    readonly property real secProgress: Math.max(0.02, Math.min(1.0, (Number(root.second) || 0) / 59.0))

    Item {
        id: layout
        anchors.centerIn: parent
        scale: root.themeScale
        implicitWidth: hudCol.implicitWidth + 32
        implicitHeight: hudCol.implicitHeight + 24

        // Top-left bracket
        Rectangle { x: 0; y: 0; width: 14; height: 2; color: root.accent }
        Rectangle { x: 0; y: 0; width: 2; height: 14; color: root.accent }

        // Bottom-right bracket
        Rectangle { x: parent.width - 14; y: parent.height - 2; width: 14; height: 2; color: root.accent }
        Rectangle { x: parent.width - 2; y: parent.height - 14; width: 2; height: 14; color: root.accent }

        Column {
            id: hudCol
            anchors.centerIn: parent
            spacing: 8

            Row {
                spacing: 10

                Rectangle {
                    width: 6
                    height: 6
                    radius: 3
                    color: root.accent
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: "CHRONO // " + (root.showWeekday ? root.weekday.toUpperCase() : "LOCAL")
                    color: root.accent
                    font.family: root.fontFamily !== "" ? root.fontFamily : "monospace"
                    font.pixelSize: 12
                    font.letterSpacing: 2.5
                    font.weight: Font.Bold
                }
            }

            Row {
                spacing: 10

                Text {
                    id: hudMain
                    text: root.hour + ":" + root.minute
                    color: root.foreground
                    font.family: root.fontFamily !== "" ? root.fontFamily : "monospace"
                    font.pixelSize: 82
                    font.weight: Font.Bold
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Text {
                        visible: root.showSeconds
                        text: root.second
                        color: root.accent
                        font.family: root.fontFamily !== "" ? root.fontFamily : "monospace"
                        font.pixelSize: 28
                        font.weight: Font.Bold
                    }

                    Text {
                        visible: root.is12h
                        text: root.ampm
                        color: root.muted
                        font.family: root.fontFamily !== "" ? root.fontFamily : "monospace"
                        font.pixelSize: 13
                        font.letterSpacing: 1.5
                    }
                }
            }

            // Seconds telemetry bar
            Rectangle {
                visible: root.showSeconds
                width: hudMain.implicitWidth + 48
                height: 3
                radius: 1.5
                color: Qt.rgba(1, 1, 1, 0.14)

                Rectangle {
                    width: parent.width * root.secProgress
                    height: parent.height
                    radius: 1.5
                    color: root.accent
                    Behavior on width { NumberAnimation { duration: 180 } }
                }
            }

            Text {
                visible: root.showDate
                text: "[ " + root.shortDate.toUpperCase() + " ]"
                color: root.muted
                font.family: root.fontFamily !== "" ? root.fontFamily : "monospace"
                font.pixelSize: 12
                font.letterSpacing: 2
            }
        }
    }
}

