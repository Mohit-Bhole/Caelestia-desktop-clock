// Flip — Theme 12
// Retro split-flap card aesthetic with central hinge seam and compact footer.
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

    Column {
        id: layout
        anchors.centerIn: parent
        scale: root.themeScale
        spacing: 12

        Row {
            spacing: 14

            // Hour flip card
            Rectangle {
                width: 126
                height: 132
                radius: 18
                color: Qt.rgba(0.08, 0.09, 0.12, 0.72)
                border.width: 1.5
                border.color: root.accent

                Text {
                    anchors.centerIn: parent
                    text: root.hour
                    color: root.foreground
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 78
                    font.weight: Font.Bold
                }

                // Split-flap seam
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 2
                    color: "#000000"
                    opacity: 0.45
                }

                Text {
                    visible: root.is12h
                    anchors.left: parent.left
                    anchors.bottom: parent.bottom
                    anchors.margins: 8
                    text: root.ampm
                    color: root.accent
                    font.pixelSize: 11
                    font.weight: Font.Bold
                    font.letterSpacing: 1
                }
            }

            // Minute flip card
            Rectangle {
                width: 126
                height: 132
                radius: 18
                color: Qt.rgba(0.08, 0.09, 0.12, 0.72)
                border.width: 1.5
                border.color: root.muted

                Text {
                    anchors.centerIn: parent
                    text: root.minute
                    color: root.foreground
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 78
                    font.weight: Font.Bold
                }

                // Split-flap seam
                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 2
                    color: "#000000"
                    opacity: 0.45
                }

                Text {
                    visible: root.showSeconds
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 8
                    text: root.second
                    color: root.accent
                    font.family: "monospace"
                    font.pixelSize: 14
                    font.weight: Font.Bold
                }
            }
        }

        Row {
            visible: root.showWeekday || root.showDate
            spacing: 10

            Text {
                visible: root.showWeekday
                text: root.weekday.toUpperCase()
                color: root.accent
                font.pixelSize: 13
                font.weight: Font.Bold
                font.letterSpacing: 2
            }

            Text {
                visible: root.showWeekday && root.showDate
                text: "•"
                color: root.muted
                font.pixelSize: 13
            }

            Text {
                visible: root.showDate
                text: root.shortDate
                color: root.muted
                font.pixelSize: 13
                font.letterSpacing: 1
            }
        }
    }
}

