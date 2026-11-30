// Editorial — Theme 08
// Refined magazine-style typography with hairline divider and asymmetric date block.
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

    Row {
        id: layout
        anchors.centerIn: parent
        scale: root.themeScale
        spacing: 22

        // Large editorial serif numerals
        Row {
            spacing: 4
            anchors.verticalCenter: parent.verticalCenter

            Text {
                id: edHour
                text: root.hour
                color: root.foreground
                font.family: root.fontFamily !== "" ? root.fontFamily : "Serif"
                font.pixelSize: 112
                font.weight: Font.Light
                style: root.shadowStyle
                styleColor: root.shadowColor
            }

            Text {
                text: ":"
                color: root.accent
                font.family: root.fontFamily !== "" ? root.fontFamily : "Serif"
                font.pixelSize: 92
                font.weight: Font.Light
                anchors.baseline: edHour.baseline
            }

            Text {
                text: root.minute
                color: root.foreground
                font.family: root.fontFamily !== "" ? root.fontFamily : "Serif"
                font.pixelSize: 112
                font.weight: Font.Light
                font.italic: true
                style: root.shadowStyle
                styleColor: root.shadowColor
            }
        }

        // Hairline vertical rule
        Rectangle {
            width: 1
            height: 86
            anchors.verticalCenter: parent.verticalCenter
            color: root.accent
            opacity: 0.7
        }

        // Editorial metadata column
        Column {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Row {
                spacing: 8
                visible: root.showSeconds || root.is12h

                Text {
                    visible: root.showSeconds
                    text: root.second + "s"
                    color: root.accent
                    font.family: root.fontFamily !== "" ? root.fontFamily : "Serif"
                    font.pixelSize: 20
                    font.italic: true
                }

                Text {
                    visible: root.is12h
                    text: root.ampm
                    color: root.muted
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 13
                    font.letterSpacing: 2.5
                    font.weight: Font.DemiBold
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Text {
                visible: root.showWeekday
                text: root.weekday
                color: root.foreground
                font.family: root.fontFamily !== "" ? root.fontFamily : "Serif"
                font.pixelSize: 22
                font.italic: true
                style: root.shadowStyle
                styleColor: root.shadowColor
            }

            Text {
                visible: root.showDate
                text: root.shortDate.toUpperCase()
                color: root.muted
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 12
                font.letterSpacing: 2.2
                font.weight: Font.Medium
            }
        }
    }
}

