// Zen — Theme 11
// Minimalist Japanese-inspired calm layout with vertical accent bar and soft spacing.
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
        spacing: 20

        // Vertical ink-stroke accent bar
        Rectangle {
            width: 3
            height: zenCol.implicitHeight
            radius: 1.5
            color: root.accent
            anchors.verticalCenter: parent.verticalCenter
        }

        Column {
            id: zenCol
            spacing: 10

            Text {
                visible: root.showWeekday
                text: root.weekday.toUpperCase()
                color: root.muted
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 13
                font.letterSpacing: 5
                font.weight: Font.Medium
            }

            Row {
                spacing: 14

                Text {
                    text: root.hour
                    color: root.foreground
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 88
                    font.weight: Font.ExtraLight
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Text {
                    text: "·"
                    color: root.accent
                    font.pixelSize: 64
                    font.weight: Font.Light
                    anchors.verticalCenter: parent.verticalCenter
                }

                Text {
                    text: root.minute
                    color: root.foreground
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 88
                    font.weight: Font.ExtraLight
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
                        font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                        font.pixelSize: 22
                        font.weight: Font.Light
                    }

                    Text {
                        visible: root.is12h
                        text: root.ampm
                        color: root.muted
                        font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                        font.pixelSize: 12
                        font.letterSpacing: 2
                    }
                }
            }

            Text {
                visible: root.showDate
                text: root.shortDate
                color: root.muted
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 15
                font.letterSpacing: 2
                style: root.shadowStyle
                styleColor: root.shadowColor
            }
        }
    }
}

