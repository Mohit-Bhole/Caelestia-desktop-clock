// Swiss — Theme 13
// Structured International Typographic Style with bold numerals and horizontal rule.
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
        spacing: 8

        // Top Swiss metadata row
        Row {
            width: swissTime.implicitWidth
            spacing: 10

            Rectangle {
                width: 10
                height: 10
                radius: 5
                color: root.accent
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                visible: root.showWeekday
                text: root.weekday.toUpperCase()
                color: root.foreground
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 15
                font.weight: Font.Bold
                font.letterSpacing: 2
            }

            Text {
                visible: root.is12h
                text: root.ampm
                color: root.accent
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 15
                font.weight: Font.Bold
                font.letterSpacing: 1.5
            }
        }

        // Bold grid-aligned time
        Text {
            id: swissTime
            text: root.hour + ":" + root.minute + (root.showSeconds ? ":" + root.second : "")
            color: root.foreground
            font.family: root.fontFamily !== "" ? root.fontFamily : font.family
            font.pixelSize: 94
            font.weight: Font.Black
            font.letterSpacing: -3
            style: root.shadowStyle
            styleColor: root.shadowColor
        }

        // Crisp horizontal rule
        Rectangle {
            width: swissTime.implicitWidth
            height: 3
            color: root.accent
        }

        // Date footer
        Text {
            visible: root.showDate
            text: root.date.toUpperCase()
            color: root.muted
            font.family: root.fontFamily !== "" ? root.fontFamily : font.family
            font.pixelSize: 13
            font.weight: Font.DemiBold
            font.letterSpacing: 2.2
        }
    }
}

